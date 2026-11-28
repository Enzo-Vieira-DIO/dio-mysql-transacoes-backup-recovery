-- ============================================================
-- PARTE 1 – TRANSAÇÕES BÁSICAS (MySQL)
-- ============================================================
-- Objetivo: Demonstrar controle explícito de transações
-- Requisito: SET autocommit = 0 antes de iniciar
-- ============================================================

USE ecommerce;

-- ------------------------------------------------------------
-- 1. DESABILITA AUTOCOMMIT (OBRIGATÓRIO)
-- ------------------------------------------------------------
-- Sem isso, cada statement faz commit automático
SET autocommit = 0;

-- ------------------------------------------------------------
-- 2. EXEMPLO 1: Transferência simples entre contas (COMMIT)
-- ------------------------------------------------------------
START TRANSACTION;

-- Debita da conta 1
UPDATE contas SET saldo = saldo - 100.00 WHERE id = 1;

-- Credita na conta 2
UPDATE contas SET saldo = saldo + 100.00 WHERE id = 2;

-- Verifica saldos intermediários
SELECT id, cliente_id, saldo FROM contas WHERE id IN (1,2);

-- Tudo OK → confirma a transação
COMMIT;

-- Reabilita autocommit
SET autocommit = 1;

-- ------------------------------------------------------------
-- 3. EXEMPLO 2: Transação com ROLLBACK (simulação de erro)
-- ------------------------------------------------------------
SET autocommit = 0;
START TRANSACTION;

-- Tenta debitar valor maior que o saldo
UPDATE contas SET saldo = saldo - 5000.00 WHERE id = 3;

-- Verifica se saldo ficou negativo (regra de negócio)
SELECT id, saldo FROM contas WHERE id = 3;

-- Suponha que a aplicação detecta erro → desfaz tudo
ROLLBACK;

SET autocommit = 1;

-- ------------------------------------------------------------
-- 4. EXEMPLO 3: Pedido com múltiplas tabelas (atomicidade)
-- ------------------------------------------------------------
-- Cenário: Cliente faz pedido → baixa estoque + cria pedido + itens
-- Se qualquer passo falha, tudo é desfeito

SET autocommit = 0;
START TRANSACTION;

-- Passo 1: Cria pedido
INSERT INTO pedidos (cliente_id, status, total) VALUES (1, 'pendente', 0);
SET @pedido_id = LAST_INSERT_ID();

-- Passo 2: Adiciona itens e calcula total
INSERT INTO pedido_itens (pedido_id, produto_id, quantidade, preco_unitario)
VALUES (@pedido_id, 1, 1, 4500.00);  -- 1 Notebook

INSERT INTO pedido_itens (pedido_id, produto_id, quantidade, preco_unitario)
VALUES (@pedido_id, 2, 2, 120.00);   -- 2 Mouse

-- Passo 3: Atualiza total do pedido
UPDATE pedidos p
JOIN (
    SELECT pedido_id, SUM(quantidade * preco_unitario) AS subtotal
    FROM pedido_itens WHERE pedido_id = @pedido_id
) pi ON p.id = pi.pedido_id
SET p.total = pi.subtotal, p.status = 'pago'
WHERE p.id = @pedido_id;

-- Passo 4: Baixa estoque
UPDATE produtos SET estoque = estoque - 1 WHERE id = 1;
UPDATE produtos SET estoque = estoque - 2 WHERE id = 2;

-- Verifica resultado
SELECT * FROM pedidos WHERE id = @pedido_id;
SELECT * FROM pedido_itens WHERE pedido_id = @pedido_id;
SELECT id, nome, estoque FROM produtos WHERE id IN (1,2);

-- Se tudo OK:
COMMIT;
-- Se erro em qualquer passo:
-- ROLLBACK;

SET autocommit = 1;

-- ------------------------------------------------------------
-- 5. EXEMPLO 4: SAVEPOINT (rollback parcial)
-- ------------------------------------------------------------
SET autocommit = 0;
START TRANSACTION;

-- Operação 1
UPDATE contas SET saldo = saldo + 50.00 WHERE id = 1;
SAVEPOINT apos_credito_1;

-- Operação 2 (pode falhar)
UPDATE contas SET saldo = saldo - 30.00 WHERE id = 2;
SAVEPOINT apos_debito_2;

-- Operação 3 (simula erro)
-- UPDATE tabela_inexistente SET x = 1;  -- descomente para testar

-- Se erro na operação 3, volta ao savepoint apos_debito_2:
-- ROLLBACK TO SAVEPOINT apos_debito_2;

-- Se erro grave, volta tudo:
-- ROLLBACK;

COMMIT;
SET autocommit = 1;

-- ------------------------------------------------------------
-- RESUMO DOS COMANDOS PRINCIPAIS
-- ------------------------------------------------------------
-- SET autocommit = 0;           -- Desabilita commit automático
-- START TRANSACTION;            -- Inicia transação (alias: BEGIN)
-- COMMIT;                       -- Confirma alterações
-- ROLLBACK;                     -- Desfaz tudo desde START TRANSACTION
-- SAVEPOINT nome;               -- Marca ponto de retorno
-- ROLLBACK TO SAVEPOINT nome;   -- Desfaz até o savepoint
-- RELEASE SAVEPOINT nome;       -- Remove savepoint
-- SET autocommit = 1;           -- Reabilita autocommit