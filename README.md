# Desafio: Transações, Procedure com Rollback e Backup/Recovery - MySQL

## 📋 Visão Geral
Este projeto demonstra o uso de **transações** no MySQL, incluindo controle de transações explícitas, transações encapsuladas em **stored procedures** com tratamento de erro (rollback total e parcial via SAVEPOINT), e **backup/recovery** usando `mysqldump`.

---

## 🗂 Estrutura dos Arquivos

```
.
├── parte1_transacoes_basicas.sql      # Transações explícitas (COMMIT/ROLLBACK)
├── parte2_transacao_procedure.sql     # Procedure com tratamento de erro + SAVEPOINT
├── schema_ecommerce.sql               # Schema de exemplo (banco e-commerce)
└── backup_ecommerce.sql               # Backup gerado via mysqldump (exemplo)
```

---

## 🛠 Pré-requisitos

- MySQL 8.0+
- Acesso ao terminal (para `mysqldump`)
- Banco de dados `ecommerce` criado e populado

---

## 📖 Parte 1 – Transações Básicas

**Arquivo:** `parte1_transacoes_basicas.sql`

```sql
-- Desabilita autocommit para controle manual
SET autocommit = 0;

-- Inicia transação explícita
START TRANSACTION;

-- Exemplo: transferência entre contas (operações atômicas)
UPDATE contas SET saldo = saldo - 100.00 WHERE id = 1;
UPDATE contas SET saldo = saldo + 100.00 WHERE id = 2;

-- Verifica se deu tudo certo
SELECT * FROM contas WHERE id IN (1,2);

-- Se OK: confirma
COMMIT;

-- Se erro: desfaz tudo
-- ROLLBACK;

-- Reabilita autocommit
SET autocommit = 1;
```

**Conceitos:**
- `START TRANSACTION` / `BEGIN` – inicia bloco transacional
- `COMMIT` – persiste alterações
- `ROLLBACK` – desfaz todas as alterações desde o início
- `SET autocommit = 0` – essencial; caso contrário, cada statement faz commit automático

---

## 📖 Parte 2 – Transação em Procedure com Tratamento de Erro

**Arquivo:** `parte2_transacao_procedure.sql`

```sql
USE ecommerce;

DROP PROCEDURE IF EXISTS sp_transferencia_com_erro;

DELIMITER //

CREATE PROCEDURE sp_transferencia_com_erro(
    IN p_conta_origem INT,
    IN p_conta_destino INT,
    IN p_valor DECIMAL(10,2)
)
BEGIN
    DECLARE v_saldo_origem DECIMAL(10,2);
    DECLARE erro_sql TINYINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET erro_sql = 1;

    -- Desabilita autocommit dentro da procedure
    SET autocommit = 0;

    START TRANSACTION;

    -- SAVEPOINT para rollback parcial se necessário
    SAVEPOINT antes_transferencia;

    -- Verifica saldo
    SELECT saldo INTO v_saldo_origem FROM contas WHERE id = p_conta_origem;

    IF v_saldo_origem < p_valor THEN
        -- Saldo insuficiente → rollback parcial ao savepoint
        ROLLBACK TO SAVEPOINT antes_transferencia;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente';
    END IF;

    -- Executa transferência
    UPDATE contas SET saldo = saldo - p_valor WHERE id = p_conta_origem;
    UPDATE contas SET saldo = saldo + p_valor WHERE id = p_conta_destino;

    -- Simula erro opcional (descomente para testar ROLLBACK total)
    -- UPDATE tabela_inexistente SET x = 1;

    IF erro_sql = 1 THEN
        -- Erro grave → rollback total
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erro na transação: rollback total executado';
    ELSE
        -- Sucesso
        COMMIT;
    END IF;

    SET autocommit = 1;
END //

DELIMITER ;

-- Testar:
-- CALL sp_transferencia_com_erro(1, 2, 50.00);
-- SELECT * FROM contas WHERE id IN (1,2);
```

**Conceitos-chave:**
- `DECLARE CONTINUE HANDLER FOR SQLEXCEPTION` – captura erros SQL
- `SAVEPOINT` / `ROLLBACK TO SAVEPOINT` – rollback parcial
- `SIGNAL SQLSTATE '45000'` – lança erro customizado
- `autocommit = 0` dentro da procedure – garante controle transacional

---

## 📖 Parte 3 – Backup & Recovery com mysqldump

### Backup (linha de comando)

```bash
# Backup completo do banco ecommerce (com procedures, events, triggers)
mysqldump -u root -p \
  --routines --events --triggers \
  --single-transaction \
  --databases ecommerce > backup_ecommerce_$(date +%F).sql

# Backup apenas de procedures/events (para versionar rotinas separadamente)
mysqldump -u root -p \
  --no-data --routines --events --triggers \
  --databases ecommerce > rotinas_ecommerce_$(date +%F).sql
```

### Recovery (restaurar)

```bash
# Restaurar backup completo
mysql -u root -p < backup_ecommerce_2026-11-28.sql

# Ou via MySQL client
SOURCE backup_ecommerce_2026-11-28.sql;
```

### Opções importantes do mysqldump

| Opção | Descrição |
|-------|-----------|
| `--routines` | Inclui stored procedures/functions |
| `--events` | Inclui events do Event Scheduler |
| `--triggers` | Inclui triggers |
| `--single-transaction` | Backup consistente (InnoDB) sem travar tabelas |
| `--databases` | Permite múltiplos bancos; inclui `CREATE DATABASE` |
| `--no-data` | Apenas estrutura (schema + rotinas) |

---

## 🚀 Como Executar

1. **Crie o banco e tabelas:**
   ```bash
   mysql -u root -p < schema_ecommerce.sql
   ```

2. **Rode a Parte 1:**
   ```bash
   mysql -u root -p < parte1_transacoes_basicas.sql
   ```

3. **Crie a procedure (Parte 2):**
   ```bash
   mysql -u root -p < parte2_transacao_procedure.sql
   ```

4. **Teste a procedure:**
   ```sql
   CALL sp_transferencia_com_erro(1, 2, 50.00);
   ```

5. **Gere o backup (Parte 3):**
   ```bash
   mysqldump -u root -p --routines --events --triggers --single-transaction --databases ecommerce > backup_ecommerce.sql
   ```

6. **Suba no GitHub:**
   - `parte1_transacoes_basicas.sql`
   - `parte2_transacao_procedure.sql`
   - `backup_ecommerce.sql` (ou versionado com data)

---

## ✅ Checklist de Entrega

- [ ] Script Parte 1: transações com `START TRANSACTION`, `COMMIT`, `ROLLBACK`
- [ ] Script Parte 2: procedure com `HANDLER`, `SAVEPOINT`, `ROLLBACK TO SAVEPOINT`, `SIGNAL`
- [ ] Backup gerado via `mysqldump` com `--routines --events --triggers`
- [ ] Arquivos no repositório GitHub

---

## 📚 Referências

- [MySQL Transaction Statements](https://dev.mysql.com/doc/refman/8.0/en/transaction-statements.html)
- [SAVEPOINT and ROLLBACK TO SAVEPOINT](https://dev.mysql.com/doc/refman/8.0/en/savepoint.html)
- [mysqldump Documentation](https://dev.mysql.com/doc/refman/8.0/en/mysqldump.html)
- [Condition Handling](https://dev.mysql.com/doc/refman/8.0/en/condition-handling.html)