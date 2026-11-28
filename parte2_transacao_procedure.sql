-- ============================================================
-- PARTE 2 – TRANSAÇÃO COM PROCEDURE + TRATAMENTO DE ERRO
-- ============================================================
-- Objetivo: Encapsular transação em stored procedure com:
--   - Handler de exceção (SQLEXCEPTION)
--   - SAVEPOINT para rollback parcial
--   - ROLLBACK total em erro grave
--   - SIGNAL para erro customizado
-- ============================================================

USE ecommerce;

-- Remove procedure anterior se existir
DROP PROCEDURE IF EXISTS sp_transferencia_com_erro;
DROP PROCEDURE IF EXISTS sp_pedido_com_estoque;
DROP PROCEDURE IF EXISTS sp_exemplo_savepoint_parcial;

-- ============================================================
-- PROCEDURE 1: Transferência com validação e rollback parcial
-- ============================================================
DELIMITER //

CREATE PROCEDURE sp_transferencia_com_erro(
    IN p_conta_origem INT,
    IN p_conta_destino INT,
    IN p_valor DECIMAL(10,2)
)
BEGIN
    -- Variáveis
    DECLARE v_saldo_origem DECIMAL(12,2);
    DECLARE v_saldo_destino DECIMAL(12,2);
    DECLARE erro_sql TINYINT DEFAULT 0;
    DECLARE erro_negocio TINYINT DEFAULT 0;
    DECLARE msg_erro VARCHAR(255);

    -- Handler para erros SQL (ex: deadlock, constraint, tabela inexistente)
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET erro_sql = 1;
        GET DIAGNOSTICS CONDITION 1
            msg_erro = MESSAGE_TEXT;
    END;

    -- Handler para warnings (opcional)
    DECLARE CONTINUE HANDLER FOR SQLWARNING
    BEGIN
        -- Apenas loga, não interrompe
    END;

    -- Desabilita autocommit DENTRO da procedure
    SET autocommit = 0;

    START TRANSACTION;

    -- SAVEPOINT inicial (para rollback parcial se regra de negócio falhar)
    SAVEPOINT sp_inicio_transferencia;

    -- --------------------------------------------------------
    -- VALIDAÇÕES DE NEGÓCIO (rollback parcial via SAVEPOINT)
    -- --------------------------------------------------------

    -- 1. Verifica se contas existem
    SELECT COUNT(*) INTO @contas_existem
    FROM contas WHERE id IN (p_conta_origem, p_conta_destino);

    IF @contas_existem <> 2 THEN
        SET erro_negocio = 1;
        SET msg_erro = 'Uma ou ambas as contas não existem';
        ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
    END IF;

    -- 2. Verifica saldo suficiente (apenas se contas existem)
    IF erro_negocio = 0 THEN
        SELECT saldo INTO v_saldo_origem FROM contas WHERE id = p_conta_origem;

        IF v_saldo_origem < p_valor THEN
            SET erro_negocio = 1;
            SET msg_erro = CONCAT('Saldo insuficiente: disponível ', v_saldo_origem, ', solicitado ', p_valor);
            ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
        END IF;
    END IF;

    -- 3. Verifica se não é transferência para a mesma conta
    IF erro_negocio = 0 AND p_conta_origem = p_conta_destino THEN
        SET erro_negocio = 1;
        SET msg_erro = 'Conta de origem e destino não podem ser a mesma';
        ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
    END IF;

    -- --------------------------------------------------------
    -- EXECUÇÃO DA TRANSFERÊNCIA (se passou nas validações)
    -- --------------------------------------------------------
    IF erro_negocio = 0 THEN
        -- SAVEPOINT antes das updates (para rollback parcial se der erro SQL)
        SAVEPOINT sp_antes_updates;

        -- Debita origem
        UPDATE contas SET saldo = saldo - p_valor WHERE id = p_conta_origem;

        -- Credita destino
        UPDATE contas SET saldo = saldo + p_valor WHERE id = p_conta_destino;

        -- Registra na auditoria
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor),
                'sucesso');
    END IF;

    -- --------------------------------------------------------
    -- DECISÃO FINAL: COMMIT ou ROLLBACK TOTAL
    -- --------------------------------------------------------
    IF erro_sql = 1 THEN
        -- Erro SQL grave (deadlock, constraint, etc.) → ROLLBACK TOTAL
        ROLLBACK;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_ERRO_SQL',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor, 'erro', msg_erro),
                'falha');

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = CONCAT('Erro SQL na transação: ', msg_erro, ' - ROLLBACK TOTAL executado');

    ELSEIF erro_negocio = 1 THEN
        -- Erro de negócio (já fez rollback parcial ao savepoint inicial)
        -- O savepoint já desfez as updates, mas a transação ainda está aberta
        -- Fazemos COMMIT para fechar a transação (já está "limpa" após rollback ao savepoint)
        COMMIT;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_ERRO_NEGOCIO',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor, 'erro', msg_erro),
                'rollback_parcial');

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = CONCAT('Erro de negócio: ', msg_erro, ' - Rollback parcial executado');

    ELSE
        -- Sucesso total
        COMMIT;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_SUCESSO',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor),
                'sucesso');
    END IF;

    -- Reabilita autocommit
    SET autocommit = 1;

END //

DELIMITER ;

-- ============================================================
-- PROCEDURE 2: Pedido com baixa de estoque (exemplo completo)
-- ============================================================
DELIMITER //

CREATE PROCEDURE sp_pedido_com_estoque(
    IN p_cliente_id INT,
    IN p_itens JSON,  -- Ex: '[{"produto_id":1,"quantidade":2},{"produto_id":2,"quantidade":1}]'
    OUT p_pedido_id INT,
    OUT p_status VARCHAR(50),
    OUT p_msg VARCHAR(255)
)
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0;
    DECLARE v_quantidade INT;
    DECLARE v_produto_id INT;
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_estoque_atual INT;
    DECLARE i INT DEFAULT 0;
    DECLARE n_itens INT;
    DECLARE erro_sql TINYINT DEFAULT 0;
    DECLARE erro_negocio TINYINT DEFAULT 0;
    DECLARE msg_erro VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET erro_sql = 1;
        GET DIAGNOSTICS CONDITION 1 msg_erro = MESSAGE_TEXT;
    END;

    SET autocommit = 0;
    START TRANSACTION;

    SAVEPOINT sp_inicio_pedido;

    -- Cria pedido inicial
    INSERT INTO pedidos (cliente_id, status, total) VALUES (p_cliente_id, 'processando', 0);
    SET p_pedido_id = LAST_INSERT_ID();

    -- Processa cada item do JSON
    SET n_itens = JSON_LENGTH(p_itens);

    WHILE i < n_itens AND erro_negocio = 0 DO
        SET v_produto_id = JSON_EXTRACT(p_itens, CONCAT('$[', i, '].produto_id'));
        SET v_quantidade = JSON_EXTRACT(p_itens, CONCAT('$[', i, '].quantidade'));

        -- Verifica estoque
        SELECT estoque, preco INTO v_estoque_atual, v_preco
        FROM produtos WHERE id = v_produto_id;

        IF v_estoque_atual < v_quantidade THEN
            SET erro_negocio = 1;
            SET msg_erro = CONCAT('Estoque insuficiente para produto ', v_produto_id,
                                  ': disponível ', v_estoque_atual, ', solicitado ', v_quantidade);
            ROLLBACK TO SAVEPOINT sp_inicio_pedido;
        ELSE
            -- Adiciona item
            INSERT INTO pedido_itens (pedido_id, produto_id, quantidade, preco_unitario)
            VALUES (p_pedido_id, v_produto_id, v_quantidade, v_preco);

            -- Baixa estoque
            UPDATE produtos SET estoque = estoque - v_quantidade WHERE id = v_produto_id;

            SET v_total = v_total + (v_quantidade * v_preco);
        END IF;

        SET i = i + 1;
    END WHILE;

    -- Atualiza total do pedido
    IF erro_negocio = 0 THEN
        UPDATE pedidos SET total = v_total, status = 'confirmado' WHERE id = p_pedido_id;
    END IF;

    -- Decisão final
    IF erro_sql = 1 THEN
        ROLLBACK;
        SET p_status = 'erro_sql';
        SET p_msg = CONCAT('Erro SQL: ', msg_erro);
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('PEDIDO_ERRO_SQL', JSON_OBJECT('cliente', p_cliente_id, 'erro', msg_erro), 'falha');
    ELSEIF erro_negocio = 1 THEN
        COMMIT;  -- Transação limpa após rollback ao savepoint
        SET p_status = 'erro_negocio';
        SET p_msg = msg_erro;
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('PEDIDO_ERRO_NEGOCIO', JSON_OBJECT('cliente', p_cliente_id, 'erro', msg_erro), 'rollback_parcial');
    ELSE
        COMMIT;
        SET p_status = 'sucesso';
        SET p_msg = CONCAT('Pedido ', p_pedido_id, ' criado com sucesso. Total: ', v_total);
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('PEDIDO_SUCESSO', JSON_OBJECT('pedido_id', p_pedido_id, 'total', v_total), 'sucesso');
    END IF;

    SET autocommit = 1;
END //

DELIMITER ;

-- ============================================================
-- PROCEDURE 3: Exemplo didático de SAVEPOINT parcial
-- ============================================================
DELIMITER //

CREATE PROCEDURE sp_exemplo_savepoint_parcial(
    IN p_conta_id INT,
    IN p_valor1 DECIMAL(10,2),
    IN p_valor2 DECIMAL(10,2),
    IN p_simular_erro TINYINT  -- 1 = simula erro na 2ª operação
)
BEGIN
    DECLARE erro_sql TINYINT DEFAULT 0;
    DECLARE msg_erro VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET erro_sql = 1;
        GET DIAGNOSTICS CONDITION 1 msg_erro = MESSAGE_TEXT;
    END;

    SET autocommit = 0;
    START TRANSACTION;

    -- Operação 1: Crédito
    UPDATE contas SET saldo = saldo + p_valor1 WHERE id = p_conta_id;
    SAVEPOINT sp_apos_credito;

    -- Operação 2: Débito (pode falhar)
    UPDATE contas SET saldo = saldo - p_valor2 WHERE id = p_conta_id;
    SAVEPOINT sp_apos_debito;

    -- Operação 3: Simula erro se solicitado
    IF p_simular_erro = 1 THEN
        -- Força erro SQL (tabela inexistente)
        INSERT INTO tabela_que_nao_existe (col) VALUES ('teste');
    END IF;

    -- Decisão
    IF erro_sql = 1 THEN
        -- Erro na operação 3 → volta ao savepoint após débito (mantém crédito + débito)
        ROLLBACK TO SAVEPOINT sp_apos_debito;
        COMMIT;
        SELECT 'Rollback parcial: operação 3 desfeita, crédito e débito mantidos' AS resultado;
    ELSE
        COMMIT;
        SELECT 'Transação completa: todas operações confirmadas' AS resultado;
    END IF;

    SET autocommit = 1;
END //

DELIMITER ;

-- ============================================================
-- TESTES
-- ============================================================
-- Teste 1: Transferência válida
-- CALL sp_transferencia_com_erro(1, 2, 100.00);
-- SELECT * FROM contas WHERE id IN (1,2);

-- Teste 2: Saldo insuficiente (rollback parcial)
-- CALL sp_transferencia_com_erro(1, 2, 999999.00);
-- SELECT * FROM contas WHERE id IN (1,2);

-- Teste 3: Conta inexistente (rollback parcial)
-- CALL sp_transferencia_com_erro(999, 2, 50.00);

-- Teste 4: Pedido com estoque
-- CALL sp_pedido_com_estoque(1, '[{"produto_id":1,"quantidade":1},{"produto_id":2,"quantidade":2}]', @pid, @status, @msg);
-- SELECT @pid, @status, @msg;

-- Teste 5: Savepoint parcial
-- CALL sp_exemplo_savepoint_parcial(1, 200, 50, 0);  -- sem erro
-- CALL sp_exemplo_savepoint_parcial(1, 200, 50, 1);  -- com erro na 3ª op

-- Ver auditoria
-- SELECT * FROM auditoria_transacoes ORDER BY id DESC LIMIT 10;