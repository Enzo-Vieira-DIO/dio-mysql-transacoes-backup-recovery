-- ============================================================
-- BACKUP E-COMMERCE (Exemplo gerado via mysqldump)
-- ============================================================
-- Comando usado:
-- mysqldump -u root -p \
--   --routines --events --triggers \
--   --single-transaction \
--   --databases ecommerce > backup_ecommerce_2026-11-28.sql
-- ============================================================

-- MySQL dump 10.13  Distrib 8.0.36, for Linux (x86_64)
--
-- Host: localhost    Database: ecommerce
-- ------------------------------------------------------
-- Server version	8.0.36

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `ecommerce`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `ecommerce` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `ecommerce`;

--
-- Table structure for table `auditoria_transacoes`
--

DROP TABLE IF EXISTS `auditoria_transacoes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditoria_transacoes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `operacao` varchar(50) NOT NULL,
  `detalhes` json DEFAULT NULL,
  `status` enum('sucesso','falha','rollback_parcial') NOT NULL,
  `criado_em` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clientes`
--

DROP TABLE IF EXISTS `clientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clientes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `criado_em` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `contas`
--

DROP TABLE IF EXISTS `contas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `saldo` decimal(12,2) NOT NULL DEFAULT '0.00',
  `atualizado_em` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `contas_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pedidos`
--

DROP TABLE IF EXISTS `pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedidos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `status` enum('pendente','pago','enviado','cancelado') DEFAULT 'pendente',
  `total` decimal(10,2) NOT NULL DEFAULT '0.00',
  `criado_em` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pedido_itens`
--

DROP TABLE IF EXISTS `pedido_itens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedido_itens` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pedido_id` int NOT NULL,
  `produto_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pedido_id` (`pedido_id`),
  KEY `produto_id` (`produto_id`),
  CONSTRAINT `pedido_itens_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `pedido_itens_ibfk_2` FOREIGN KEY (`produto_id`) REFERENCES `produtos` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `produtos`
--

DROP TABLE IF EXISTS `produtos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `produtos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `preco` decimal(10,2) NOT NULL,
  `estoque` int NOT NULL DEFAULT '0',
  `criado_em` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clientes`
--

LOCK TABLES `clientes` WRITE;
/*!40000 ALTER TABLE `clientes` DISABLE KEYS */;
INSERT INTO `clientes` VALUES (1,'João Silva','joao@email.com','2026-11-28 10:00:00'),(2,'Maria Santos','maria@email.com','2026-11-28 10:00:00'),(3,'Pedro Oliveira','pedro@email.com','2026-11-28 10:00:00');
/*!40000 ALTER TABLE `clientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `contas`
--

LOCK TABLES `contas` WRITE;
/*!40000 ALTER TABLE `contas` DISABLE KEYS */;
INSERT INTO `contas` VALUES (1,1,1000.00,'2026-11-28 10:00:00'),(2,2,500.00,'2026-11-28 10:00:00'),(3,3,2000.00,'2026-11-28 10:00:00');
/*!40000 ALTER TABLE `contas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `produtos`
--

LOCK TABLES `produtos` WRITE;
/*!40000 ALTER TABLE `produtos` DISABLE KEYS */;
INSERT INTO `produtos` VALUES (1,'Notebook Gamer',4500.00,10,'2026-11-28 10:00:00'),(2,'Mouse Wireless',120.00,50,'2026-11-28 10:00:00'),(3,'Teclado Mecânico',350.00,30,'2026-11-28 10:00:00'),(4,'Monitor 27"',1200.00,15,'2026-11-28 10:00:00');
/*!40000 ALTER TABLE `produtos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'ecommerce'
--

/*!50003 DROP PROCEDURE IF EXISTS `sp_exemplo_savepoint_parcial` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 CREATE*/ /*!50020 DEFINER=`root`@`localhost`*/ /*!50003 PROCEDURE `sp_exemplo_savepoint_parcial`(
    IN p_conta_id INT,
    IN p_valor1 DECIMAL(10,2),
    IN p_valor2 DECIMAL(10,2),
    IN p_simular_erro TINYINT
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

    UPDATE contas SET saldo = saldo + p_valor1 WHERE id = p_conta_id;
    SAVEPOINT sp_apos_credito;

    UPDATE contas SET saldo = saldo - p_valor2 WHERE id = p_conta_id;
    SAVEPOINT sp_apos_debito;

    IF p_simular_erro = 1 THEN
        INSERT INTO tabela_que_nao_existe (col) VALUES ('teste');
    END IF;

    IF erro_sql = 1 THEN
        ROLLBACK TO SAVEPOINT sp_apos_debito;
        COMMIT;
        SELECT 'Rollback parcial: operação 3 desfeita, crédito e débito mantidos' AS resultado;
    ELSE
        COMMIT;
        SELECT 'Transação completa: todas operações confirmadas' AS resultado;
    END IF;

    SET autocommit = 1;
END */ ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Procedure: sp_pedido_com_estoque
--

/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_com_estoque` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 CREATE*/ /*!50020 DEFINER=`root`@`localhost`*/ /*!50003 PROCEDURE `sp_pedido_com_estoque`(
    IN p_cliente_id INT,
    IN p_itens JSON,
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

    INSERT INTO pedidos (cliente_id, status, total) VALUES (p_cliente_id, 'processando', 0);
    SET p_pedido_id = LAST_INSERT_ID();

    SET n_itens = JSON_LENGTH(p_itens);

    WHILE i < n_itens AND erro_negocio = 0 DO
        SET v_produto_id = JSON_EXTRACT(p_itens, CONCAT('$[', i, '].produto_id'));
        SET v_quantidade = JSON_EXTRACT(p_itens, CONCAT('$[', i, '].quantidade'));

        SELECT estoque, preco INTO v_estoque_atual, v_preco
        FROM produtos WHERE id = v_produto_id;

        IF v_estoque_atual < v_quantidade THEN
            SET erro_negocio = 1;
            SET msg_erro = CONCAT('Estoque insuficiente para produto ', v_produto_id,
                                  ': disponível ', v_estoque_atual, ', solicitado ', v_quantidade);
            ROLLBACK TO SAVEPOINT sp_inicio_pedido;
        ELSE
            INSERT INTO pedido_itens (pedido_id, produto_id, quantidade, preco_unitario)
            VALUES (p_pedido_id, v_produto_id, v_quantidade, v_preco);

            UPDATE produtos SET estoque = estoque - v_quantidade WHERE id = v_produto_id;

            SET v_total = v_total + (v_quantidade * v_preco);
        END IF;

        SET i = i + 1;
    END WHILE;

    IF erro_negocio = 0 THEN
        UPDATE pedidos SET total = v_total, status = 'confirmado' WHERE id = p_pedido_id;
    END IF;

    IF erro_sql = 1 THEN
        ROLLBACK;
        SET p_status = 'erro_sql';
        SET p_msg = CONCAT('Erro SQL: ', msg_erro);
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('PEDIDO_ERRO_SQL', JSON_OBJECT('cliente', p_cliente_id, 'erro', msg_erro), 'falha');
    ELSEIF erro_negocio = 1 THEN
        COMMIT;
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
END */ ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Procedure: sp_transferencia_com_erro
--

/*!50003 DROP PROCEDURE IF EXISTS `sp_transferencia_com_erro` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 CREATE*/ /*!50020 DEFINER=`root`@`localhost`*/ /*!50003 PROCEDURE `sp_transferencia_com_erro`(
    IN p_conta_origem INT,
    IN p_conta_destino INT,
    IN p_valor DECIMAL(10,2)
)
BEGIN
    DECLARE v_saldo_origem DECIMAL(12,2);
    DECLARE v_saldo_destino DECIMAL(12,2);
    DECLARE erro_sql TINYINT DEFAULT 0;
    DECLARE erro_negocio TINYINT DEFAULT 0;
    DECLARE msg_erro VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET erro_sql = 1;
        GET DIAGNOSTICS CONDITION 1
            msg_erro = MESSAGE_TEXT;
    END;

    DECLARE CONTINUE HANDLER FOR SQLWARNING
    BEGIN
    END;

    SET autocommit = 0;

    START TRANSACTION;

    SAVEPOINT sp_inicio_transferencia;

    SELECT COUNT(*) INTO @contas_existem
    FROM contas WHERE id IN (p_conta_origem, p_conta_destino);

    IF @contas_existem <> 2 THEN
        SET erro_negocio = 1;
        SET msg_erro = 'Uma ou ambas as contas não existem';
        ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
    END IF;

    IF erro_negocio = 0 THEN
        SELECT saldo INTO v_saldo_origem FROM contas WHERE id = p_conta_origem;

        IF v_saldo_origem < p_valor THEN
            SET erro_negocio = 1;
            SET msg_erro = CONCAT('Saldo insuficiente: disponível ', v_saldo_origem, ', solicitado ', p_valor);
            ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
        END IF;
    END IF;

    IF erro_negocio = 0 AND p_conta_origem = p_conta_destino THEN
        SET erro_negocio = 1;
        SET msg_erro = 'Conta de origem e destino não podem ser a mesma';
        ROLLBACK TO SAVEPOINT sp_inicio_transferencia;
    END IF;

    IF erro_negocio = 0 THEN
        SAVEPOINT sp_antes_updates;

        UPDATE contas SET saldo = saldo - p_valor WHERE id = p_conta_origem;
        UPDATE contas SET saldo = saldo + p_valor WHERE id = p_conta_destino;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor),
                'sucesso');
    END IF;

    IF erro_sql = 1 THEN
        ROLLBACK;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_ERRO_SQL',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor, 'erro', msg_erro),
                'falha');

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = CONCAT('Erro SQL na transação: ', msg_erro, ' - ROLLBACK TOTAL executado');

    ELSEIF erro_negocio = 1 THEN
        COMMIT;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_ERRO_NEGOCIO',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor, 'erro', msg_erro),
                'rollback_parcial');

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = CONCAT('Erro de negócio: ', msg_erro, ' - Rollback parcial executado');

    ELSE
        COMMIT;

        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('TRANSFERENCIA_SUCESSO',
                JSON_OBJECT('origem', p_conta_origem, 'destino', p_conta_destino, 'valor', p_valor),
                'sucesso');
    END IF;

    SET autocommit = 1;
END */ ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Event: ev_limpa_auditoria
--

DROP EVENT IF EXISTS `ev_limpa_auditoria`;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 EVENT `ev_limpa_auditoria` ON SCHEDULE EVERY 1 DAY STARTS '2026-11-28 10:00:00' ON COMPLETION NOT PRESERVE ENABLE DO DELETE FROM auditoria_transacoes WHERE criado_em < DATE_SUB(NOW(), INTERVAL 30 DAY) */ ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Trigger: trg_contas_auditoria
--

DROP TRIGGER IF EXISTS `trg_contas_auditoria`;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_contas_auditoria` AFTER UPDATE ON `contas` FOR EACH ROW BEGIN
    IF OLD.saldo <> NEW.saldo THEN
        INSERT INTO auditoria_transacoes (operacao, detalhes, status)
        VALUES ('UPDATE_SALDO', JSON_OBJECT('conta_id', NEW.id, 'saldo_antigo', OLD.saldo, 'saldo_novo', NEW.saldo), 'sucesso');
    END IF;
END */ ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-28 10:00:00