-- Schema de exemplo: Banco E-commerce
-- Base para as transações e procedures do desafio

DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce;

-- Tabela de clientes
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de produtos
CREATE TABLE produtos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de contas (para exemplo de transferência)
CREATE TABLE contas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    saldo DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

-- Tabela de pedidos
CREATE TABLE pedidos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    status ENUM('pendente','pago','enviado','cancelado') DEFAULT 'pendente',
    total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

-- Tabela de itens do pedido
CREATE TABLE pedido_itens (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id),
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

-- Tabela de log de auditoria (para demonstrar rollback parcial)
CREATE TABLE auditoria_transacoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    operacao VARCHAR(50) NOT NULL,
    detalhes JSON,
    status ENUM('sucesso','falha','rollback_parcial') NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Dados de exemplo
INSERT INTO clientes (nome, email) VALUES
('João Silva', 'joao@email.com'),
('Maria Santos', 'maria@email.com'),
('Pedro Oliveira', 'pedro@email.com');

INSERT INTO contas (cliente_id, saldo) VALUES
(1, 1000.00),
(2, 500.00),
(3, 2000.00);

INSERT INTO produtos (nome, preco, estoque) VALUES
('Notebook Gamer', 4500.00, 10),
('Mouse Wireless', 120.00, 50),
('Teclado Mecânico', 350.00, 30),
('Monitor 27"', 1200.00, 15);

-- Procedure de exemplo (será substituída pela Parte 2)
DELIMITER //
CREATE PROCEDURE sp_exemplo_simples()
BEGIN
    SELECT 'Schema e-commerce criado com sucesso' AS msg;
END //
DELIMITER ;

-- Event de exemplo (limpeza de logs antigos)
DELIMITER //
CREATE EVENT IF NOT EXISTS ev_limpa_auditoria
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
    DELETE FROM auditoria_transacoes WHERE criado_em < DATE_SUB(NOW(), INTERVAL 30 DAY) //
DELIMITER ;

-- Trigger de exemplo (auditoria de saldo)
DELIMITER //
CREATE TRIGGER trg_contas_auditoria
AFTER UPDATE ON contas
FOR EACH ROW
BEGIN
    IF OLD.saldo <> NEW.saldo THEN
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('UPDATE_SALDO', JSON_OBJECT('conta_id', NEW.id, 'saldo_antigo', OLD.saldo, 'saldo_novo', NEW.saldo), 'sucesso');
    END IF;
END //
DELIMITER ;