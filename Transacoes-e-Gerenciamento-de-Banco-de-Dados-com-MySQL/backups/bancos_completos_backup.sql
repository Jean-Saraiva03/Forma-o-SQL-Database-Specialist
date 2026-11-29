-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: ecommerce
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.5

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

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `ecommerce` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `ecommerce`;

--
-- Table structure for table `CLIENTE`
--

DROP TABLE IF EXISTS `CLIENTE`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CLIENTE` (
  `ID_CLIENTE` int NOT NULL AUTO_INCREMENT,
  `NOME` varchar(150) NOT NULL,
  `TIPO_CLIENTE` char(2) NOT NULL,
  `CPF` char(11) DEFAULT NULL,
  `CNPJ` char(14) DEFAULT NULL,
  `EMAIL` varchar(100) NOT NULL,
  `ENDERECO` varchar(200) NOT NULL,
  `DATA_CADASTRO` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`ID_CLIENTE`),
  UNIQUE KEY `EMAIL` (`EMAIL`),
  UNIQUE KEY `CPF` (`CPF`),
  UNIQUE KEY `CNPJ` (`CNPJ`),
  CONSTRAINT `CK_CLIENTE_DOC` CHECK ((((`TIPO_CLIENTE` = _latin1'PF') and (`CPF` is not null) and (`CNPJ` is null)) or ((`TIPO_CLIENTE` = _latin1'PJ') and (`CNPJ` is not null) and (`CPF` is null))))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CLIENTE`
--

LOCK TABLES `CLIENTE` WRITE;
/*!40000 ALTER TABLE `CLIENTE` DISABLE KEYS */;
INSERT INTO `CLIENTE` VALUES (1,'Ana Souza','PF','12345678901',NULL,'ana.souza@email.com','Rua das Flores, 120 - Blumenau/SC','2025-03-10'),(3,'Loja Exemplo LTDA','PJ',NULL,'33444555000122','compras@lojaexemplo.com','Rua XV de Novembro, 900 - Joinville/SC','2025-08-01');
/*!40000 ALTER TABLE `CLIENTE` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_cliente_before_delete` BEFORE DELETE ON `CLIENTE` FOR EACH ROW BEGIN
    INSERT INTO CLIENTE_EXCLUIDO
        (ID_CLIENTE, NOME, TIPO_CLIENTE, CPF, CNPJ, EMAIL, ENDERECO,
         DATA_CADASTRO, DATA_EXCLUSAO, MOTIVO, EXCLUIDO_POR)
    VALUES
        (OLD.ID_CLIENTE, OLD.NOME, OLD.TIPO_CLIENTE, OLD.CPF, OLD.CNPJ, OLD.EMAIL, OLD.ENDERECO,
         OLD.DATA_CADASTRO, NOW(), COALESCE(@motivo_exclusao, 'Não informado'), CURRENT_USER());
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `CLIENTE_EXCLUIDO`
--

DROP TABLE IF EXISTS `CLIENTE_EXCLUIDO`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CLIENTE_EXCLUIDO` (
  `ID_EXCLUSAO` int NOT NULL AUTO_INCREMENT,
  `ID_CLIENTE` int NOT NULL,
  `NOME` varchar(150) NOT NULL,
  `TIPO_CLIENTE` char(2) NOT NULL,
  `CPF` char(11) DEFAULT NULL,
  `CNPJ` char(14) DEFAULT NULL,
  `EMAIL` varchar(100) NOT NULL,
  `ENDERECO` varchar(200) NOT NULL,
  `DATA_CADASTRO` date NOT NULL,
  `DATA_EXCLUSAO` datetime NOT NULL,
  `MOTIVO` varchar(200) NOT NULL,
  `EXCLUIDO_POR` varchar(100) NOT NULL,
  PRIMARY KEY (`ID_EXCLUSAO`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CLIENTE_EXCLUIDO`
--

LOCK TABLES `CLIENTE_EXCLUIDO` WRITE;
/*!40000 ALTER TABLE `CLIENTE_EXCLUIDO` DISABLE KEYS */;
INSERT INTO `CLIENTE_EXCLUIDO` VALUES (1,4,'Carla Mendes','PF','45678912300',NULL,'carla.mendes@email.com','Rua Sete de Setembro, 33 - Blumenau/SC','2026-01-15','2026-11-29 21:16:53','SolicitaÃ§Ã£o do cliente pelo app','root@localhost'),(2,2,'Bruno Lima','PF','98765432100',NULL,'bruno.lima@email.com','Av. Brasil, 455 - Curitiba/PR','2025-06-22','2026-11-29 21:16:53','NÃ£o informado','root@localhost');
/*!40000 ALTER TABLE `CLIENTE_EXCLUIDO` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `COLABORADOR`
--

DROP TABLE IF EXISTS `COLABORADOR`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `COLABORADOR` (
  `ID_COLABORADOR` int NOT NULL AUTO_INCREMENT,
  `NOME` varchar(150) NOT NULL,
  `CPF` char(11) NOT NULL,
  `CARGO` varchar(50) NOT NULL,
  `SALARIO_BASE` decimal(10,2) NOT NULL,
  `DATA_ADMISSAO` date NOT NULL,
  PRIMARY KEY (`ID_COLABORADOR`),
  UNIQUE KEY `CPF` (`CPF`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `COLABORADOR`
--

LOCK TABLES `COLABORADOR` WRITE;
/*!40000 ALTER TABLE `COLABORADOR` DISABLE KEYS */;
INSERT INTO `COLABORADOR` VALUES (1,'Mariana Alves','11111111111','Atendente',2520.00,'2024-02-01'),(2,'Rafael Costa','22222222222','Atendente',2520.00,'2025-05-12'),(3,'PatrÃ­cia Gomes','33333333333','Supervisora de Estoque',3200.00,'2023-09-18'),(4,'VinÃ­cius Rocha','44444444444','Analista de TI Pleno',5200.00,'2026-11-29');
/*!40000 ALTER TABLE `COLABORADOR` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_colaborador_before_insert` BEFORE INSERT ON `COLABORADOR` FOR EACH ROW BEGIN
    SET NEW.NOME = TRIM(NEW.NOME);

    IF NEW.DATA_ADMISSAO IS NULL THEN
        SET NEW.DATA_ADMISSAO = CURDATE();
    END IF;

    IF NEW.SALARIO_BASE IS NULL OR NEW.SALARIO_BASE <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Salário base deve ser maior que zero.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_colaborador_before_update` BEFORE UPDATE ON `COLABORADOR` FOR EACH ROW BEGIN
    IF NEW.SALARIO_BASE <> OLD.SALARIO_BASE THEN

        IF NEW.SALARIO_BASE < OLD.SALARIO_BASE THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Redução do salário base não é permitida.';
        END IF;

        IF NEW.SALARIO_BASE > OLD.SALARIO_BASE * 1.5 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Aumento acima de 50% bloqueado. Confira o valor digitado.';
        END IF;

        INSERT INTO HISTORICO_SALARIO
            (ID_COLABORADOR, SALARIO_ANTERIOR, SALARIO_NOVO, PERCENTUAL, DATA_ALTERACAO, ALTERADO_POR)
        VALUES
            (OLD.ID_COLABORADOR, OLD.SALARIO_BASE, NEW.SALARIO_BASE,
             ROUND((NEW.SALARIO_BASE / OLD.SALARIO_BASE - 1) * 100, 2),
             NOW(), CURRENT_USER());
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `CUPOM`
--

DROP TABLE IF EXISTS `CUPOM`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CUPOM` (
  `CODIGO` varchar(20) NOT NULL,
  `PERCENTUAL` decimal(5,2) NOT NULL,
  `VALIDADE` date NOT NULL,
  `USOS` int NOT NULL DEFAULT '0',
  `LIMITE_USOS` int NOT NULL,
  PRIMARY KEY (`CODIGO`),
  CONSTRAINT `CK_CUPOM_PERCENTUAL` CHECK (((`PERCENTUAL` > 0) and (`PERCENTUAL` <= 50))),
  CONSTRAINT `CK_CUPOM_USOS` CHECK ((`USOS` <= `LIMITE_USOS`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CUPOM`
--

LOCK TABLES `CUPOM` WRITE;
/*!40000 ALTER TABLE `CUPOM` DISABLE KEYS */;
INSERT INTO `CUPOM` VALUES ('BEMVINDO10',10.00,'2030-12-31',1,1000),('BLACKFRIDAY25',25.00,'2025-11-30',0,500),('VIP15',15.00,'2030-12-31',1,1);
/*!40000 ALTER TABLE `CUPOM` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ESTOQUE`
--

DROP TABLE IF EXISTS `ESTOQUE`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ESTOQUE` (
  `ID_ESTOQUE` int NOT NULL AUTO_INCREMENT,
  `LOCAL` varchar(100) NOT NULL,
  `ID_PRODUTO` int NOT NULL,
  `QTDE_ESTOQUE` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`ID_ESTOQUE`),
  UNIQUE KEY `UQ_ESTOQUE_LOCAL_PROD` (`LOCAL`,`ID_PRODUTO`),
  KEY `FK_ESTOQUE_PRODUTO` (`ID_PRODUTO`),
  CONSTRAINT `FK_ESTOQUE_PRODUTO` FOREIGN KEY (`ID_PRODUTO`) REFERENCES `PRODUTO` (`ID_PRODUTO`),
  CONSTRAINT `CK_ESTOQUE_QTDE` CHECK ((`QTDE_ESTOQUE` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ESTOQUE`
--

LOCK TABLES `ESTOQUE` WRITE;
/*!40000 ALTER TABLE `ESTOQUE` DISABLE KEYS */;
INSERT INTO `ESTOQUE` VALUES (1,'CD Blumenau',1,98),(2,'CD Blumenau',2,39),(3,'CD Curitiba',2,15),(4,'CD Blumenau',3,8),(5,'CD Curitiba',4,0),(6,'CD Blumenau',4,20),(7,'CD Blumenau',5,57),(8,'CD Curitiba',6,4),(9,'CD Curitiba',7,30),(16,'CD Curitiba',1,20),(17,'CD Blumenau',9,200),(19,'CD Curitiba',9,80);
/*!40000 ALTER TABLE `ESTOQUE` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `HISTORICO_SALARIO`
--

DROP TABLE IF EXISTS `HISTORICO_SALARIO`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `HISTORICO_SALARIO` (
  `ID_HISTORICO` int NOT NULL AUTO_INCREMENT,
  `ID_COLABORADOR` int NOT NULL,
  `SALARIO_ANTERIOR` decimal(10,2) NOT NULL,
  `SALARIO_NOVO` decimal(10,2) NOT NULL,
  `PERCENTUAL` decimal(6,2) NOT NULL,
  `DATA_ALTERACAO` datetime NOT NULL,
  `ALTERADO_POR` varchar(100) NOT NULL,
  PRIMARY KEY (`ID_HISTORICO`),
  KEY `FK_HIST_COLABORADOR` (`ID_COLABORADOR`),
  CONSTRAINT `FK_HIST_COLABORADOR` FOREIGN KEY (`ID_COLABORADOR`) REFERENCES `COLABORADOR` (`ID_COLABORADOR`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `HISTORICO_SALARIO`
--

LOCK TABLES `HISTORICO_SALARIO` WRITE;
/*!40000 ALTER TABLE `HISTORICO_SALARIO` DISABLE KEYS */;
INSERT INTO `HISTORICO_SALARIO` VALUES (1,1,2400.00,2520.00,5.00,'2026-11-29 21:16:53','root@localhost'),(2,2,2400.00,2520.00,5.00,'2026-11-29 21:16:53','root@localhost'),(3,3,2600.00,3200.00,23.08,'2026-11-29 21:16:53','root@localhost');
/*!40000 ALTER TABLE `HISTORICO_SALARIO` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ITEM_PEDIDO`
--

DROP TABLE IF EXISTS `ITEM_PEDIDO`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ITEM_PEDIDO` (
  `ID_PEDIDO` int NOT NULL,
  `ID_PRODUTO` int NOT NULL,
  `LOCAL_SAIDA` varchar(100) NOT NULL,
  `QTDE` int NOT NULL,
  `VALOR_UNITARIO` decimal(10,2) NOT NULL,
  PRIMARY KEY (`ID_PEDIDO`,`ID_PRODUTO`),
  KEY `FK_ITEM_PRODUTO` (`ID_PRODUTO`),
  CONSTRAINT `FK_ITEM_PEDIDO` FOREIGN KEY (`ID_PEDIDO`) REFERENCES `PEDIDO` (`ID_PEDIDO`),
  CONSTRAINT `FK_ITEM_PRODUTO` FOREIGN KEY (`ID_PRODUTO`) REFERENCES `PRODUTO` (`ID_PRODUTO`),
  CONSTRAINT `CK_ITEM_QTDE` CHECK ((`QTDE` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ITEM_PEDIDO`
--

LOCK TABLES `ITEM_PEDIDO` WRITE;
/*!40000 ALTER TABLE `ITEM_PEDIDO` DISABLE KEYS */;
INSERT INTO `ITEM_PEDIDO` VALUES (1,1,'CD Blumenau',2,49.90),(2,4,'CD Blumenau',5,189.90),(3,5,'CD Blumenau',3,84.90),(4,6,'CD Curitiba',1,89.00),(5,2,'CD Blumenau',1,159.90);
/*!40000 ALTER TABLE `ITEM_PEDIDO` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `PEDIDO`
--

DROP TABLE IF EXISTS `PEDIDO`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PEDIDO` (
  `ID_PEDIDO` int NOT NULL AUTO_INCREMENT,
  `ID_CLIENTE` int NOT NULL,
  `DATA_PEDIDO` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `STATUS` varchar(15) NOT NULL DEFAULT 'CONFIRMADO',
  `VALOR_PRODUTOS` decimal(10,2) NOT NULL,
  `DESCONTO` decimal(10,2) NOT NULL DEFAULT '0.00',
  `CODIGO_CUPOM` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`ID_PEDIDO`),
  KEY `FK_PEDIDO_CLIENTE` (`ID_CLIENTE`),
  KEY `FK_PEDIDO_CUPOM` (`CODIGO_CUPOM`),
  CONSTRAINT `FK_PEDIDO_CLIENTE` FOREIGN KEY (`ID_CLIENTE`) REFERENCES `CLIENTE` (`ID_CLIENTE`),
  CONSTRAINT `FK_PEDIDO_CUPOM` FOREIGN KEY (`CODIGO_CUPOM`) REFERENCES `CUPOM` (`CODIGO`),
  CONSTRAINT `CK_PEDIDO_STATUS` CHECK ((`STATUS` in (_latin1'CONFIRMADO',_latin1'ENVIADO',_latin1'ENTREGUE',_latin1'CANCELADO')))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PEDIDO`
--

LOCK TABLES `PEDIDO` WRITE;
/*!40000 ALTER TABLE `PEDIDO` DISABLE KEYS */;
INSERT INTO `PEDIDO` VALUES (1,1,'2026-11-29 21:16:53','CONFIRMADO',99.80,9.98,'BEMVINDO10'),(2,3,'2026-11-29 21:16:53','CONFIRMADO',949.50,0.00,NULL),(3,3,'2026-11-29 21:16:53','CONFIRMADO',254.70,0.00,NULL),(4,1,'2026-11-29 21:16:53','CONFIRMADO',89.00,0.00,NULL),(5,1,'2026-11-29 21:16:53','CONFIRMADO',159.90,0.00,NULL);
/*!40000 ALTER TABLE `PEDIDO` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `PRODUTO`
--

DROP TABLE IF EXISTS `PRODUTO`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PRODUTO` (
  `ID_PRODUTO` int NOT NULL AUTO_INCREMENT,
  `DESCRICAO` varchar(150) NOT NULL,
  `CATEGORIA` varchar(50) NOT NULL,
  `VALOR` decimal(10,2) NOT NULL,
  PRIMARY KEY (`ID_PRODUTO`),
  CONSTRAINT `CK_PRODUTO_VALOR` CHECK ((`VALOR` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PRODUTO`
--

LOCK TABLES `PRODUTO` WRITE;
/*!40000 ALTER TABLE `PRODUTO` DISABLE KEYS */;
INSERT INTO `PRODUTO` VALUES (1,'Camiseta BÃ¡sica AlgodÃ£o','VestuÃ¡rio',49.90),(2,'CalÃ§a Jeans Slim','VestuÃ¡rio',159.90),(3,'TÃªnis Esportivo','CalÃ§ados',299.00),(4,'Fone de Ouvido Bluetooth','EletrÃ´nicos',189.90),(5,'Mouse Sem Fio','EletrÃ´nicos',84.90),(6,'Garrafa TÃ©rmica 1L','Casa',89.00),(7,'LuminÃ¡ria de Mesa LED','Casa',129.90),(9,'Caderno UniversitÃ¡rio 10 MatÃ©rias','Papelaria',32.90);
/*!40000 ALTER TABLE `PRODUTO` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'ecommerce'
--
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `evt_expurgo_clientes_excluidos` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = latin1 */ ;;
/*!50003 SET character_set_results = latin1 */ ;;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `evt_expurgo_clientes_excluidos` ON SCHEDULE EVERY 1 MONTH STARTS '2026-11-30 03:00:00' ON COMPLETION NOT PRESERVE ENABLE COMMENT 'Remove registros de clientes excluÃ­dos hÃ¡ mais de 5 anos' DO DELETE FROM CLIENTE_EXCLUIDO
        WHERE  DATA_EXCLUSAO < NOW() - INTERVAL 5 YEAR */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;

--
-- Dumping routines for database 'ecommerce'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_produto` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_produto`(
    IN p_acao        TINYINT,
    IN p_id_produto  INT,
    IN p_descricao   VARCHAR(150),
    IN p_categoria   VARCHAR(50),
    IN p_valor       DECIMAL(10,2)
)
BEGIN
    DECLARE v_estoque INT DEFAULT 0;

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    
    IF p_acao IN (3, 4)
       AND NOT EXISTS (SELECT 1 FROM PRODUTO WHERE ID_PRODUTO = p_id_produto) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Produto não encontrado.';
    END IF;

    
    IF p_valor < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O valor do produto não pode ser negativo.';
    END IF;

    
    IF p_acao = 1 THEN
        SELECT P.ID_PRODUTO,
               P.DESCRICAO,
               P.CATEGORIA,
               P.VALOR,
               COALESCE(SUM(E.QTDE_ESTOQUE), 0) AS ESTOQUE_TOTAL
        FROM   PRODUTO P
        LEFT   JOIN ESTOQUE E ON E.ID_PRODUTO = P.ID_PRODUTO
        WHERE  p_id_produto IS NULL OR P.ID_PRODUTO = p_id_produto
        GROUP  BY P.ID_PRODUTO, P.DESCRICAO, P.CATEGORIA, P.VALOR
        ORDER  BY P.ID_PRODUTO;

    
    ELSEIF p_acao = 2 THEN
        IF p_descricao IS NULL OR p_categoria IS NULL OR p_valor IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Para inserir, informe descrição, categoria e valor.';
        END IF;

        INSERT INTO PRODUTO (DESCRICAO, CATEGORIA, VALOR)
        VALUES (p_descricao, p_categoria, p_valor);

        SELECT LAST_INSERT_ID() AS ID_PRODUTO_CRIADO,
               'Produto inserido.' AS MENSAGEM;

    
    ELSEIF p_acao = 3 THEN
        UPDATE PRODUTO
        SET    DESCRICAO = COALESCE(p_descricao, DESCRICAO),
               CATEGORIA = COALESCE(p_categoria, CATEGORIA),
               VALOR     = COALESCE(p_valor,     VALOR)
        WHERE  ID_PRODUTO = p_id_produto;

        SELECT p_id_produto AS ID_PRODUTO, 'Produto atualizado.' AS MENSAGEM;

    
    ELSEIF p_acao = 4 THEN
        SELECT COALESCE(SUM(QTDE_ESTOQUE), 0) INTO v_estoque
        FROM   ESTOQUE
        WHERE  ID_PRODUTO = p_id_produto;

        IF v_estoque > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Produto ainda tem unidades em estoque e não pode ser removido.';
        END IF;

        START TRANSACTION;
            DELETE FROM ESTOQUE WHERE ID_PRODUTO = p_id_produto;   
            DELETE FROM PRODUTO WHERE ID_PRODUTO = p_id_produto;
        COMMIT;

        SELECT p_id_produto AS ID_PRODUTO, 'Produto removido.' AS MENSAGEM;

    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ação inválida. Use 1 (select), 2 (insert), 3 (update) ou 4 (delete).';
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_pedido` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_pedido`(
    IN p_id_cliente  INT,
    IN p_id_produto  INT,
    IN p_qtde        INT,
    IN p_cupom       VARCHAR(20)    
)
BEGIN
    DECLARE v_valor_unit  DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_local       VARCHAR(100)  DEFAULT NULL;
    DECLARE v_id_pedido   INT           DEFAULT NULL;
    DECLARE v_percentual  DECIMAL(5,2)  DEFAULT NULL;
    DECLARE v_validade    DATE          DEFAULT NULL;
    DECLARE v_msg_cupom   VARCHAR(255)  DEFAULT 'Sem cupom';

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_qtde IS NULL OR p_qtde <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade deve ser maior que zero.';
    END IF;

    START TRANSACTION;

        
        IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE ID_CLIENTE = p_id_cliente) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente não encontrado.';
        END IF;

        
        SELECT VALOR INTO v_valor_unit
        FROM   PRODUTO
        WHERE  ID_PRODUTO = p_id_produto;

        IF v_valor_unit IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Produto não encontrado.';
        END IF;

        
        INSERT INTO PEDIDO (ID_CLIENTE, VALOR_PRODUTOS)
        VALUES (p_id_cliente, v_valor_unit * p_qtde);

        SET v_id_pedido = LAST_INSERT_ID();

        
        SELECT LOCAL INTO v_local
        FROM   ESTOQUE
        WHERE  ID_PRODUTO   = p_id_produto
          AND  QTDE_ESTOQUE >= p_qtde
        ORDER  BY QTDE_ESTOQUE DESC
        LIMIT  1
        FOR UPDATE;

        
        
        IF v_local IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estoque insuficiente em todos os CDs.';
        END IF;

        
        INSERT INTO ITEM_PEDIDO (ID_PEDIDO, ID_PRODUTO, LOCAL_SAIDA, QTDE, VALOR_UNITARIO)
        VALUES (v_id_pedido, p_id_produto, v_local, p_qtde, v_valor_unit);

        
        UPDATE ESTOQUE
        SET    QTDE_ESTOQUE = QTDE_ESTOQUE - p_qtde
        WHERE  ID_PRODUTO = p_id_produto AND LOCAL = v_local;

        
        
        SAVEPOINT sp_antes_cupom;

        
        IF p_cupom IS NOT NULL THEN
            bloco_cupom: BEGIN
                
                DECLARE EXIT HANDLER FOR SQLEXCEPTION
                BEGIN
                    GET DIAGNOSTICS CONDITION 1 v_msg_cupom = MESSAGE_TEXT;
                    ROLLBACK TO SAVEPOINT sp_antes_cupom;
                    SET v_msg_cupom = CONCAT('Cupom não aplicado: ', v_msg_cupom,
                                             ' Pedido mantido sem desconto.');
                END;

                SELECT PERCENTUAL, VALIDADE INTO v_percentual, v_validade
                FROM   CUPOM
                WHERE  CODIGO = p_cupom
                FOR UPDATE;

                IF v_percentual IS NULL THEN
                    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'cupom inexistente.';
                END IF;

                IF v_validade < CURDATE() THEN
                    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'cupom vencido.';
                END IF;

                
                
                UPDATE CUPOM SET USOS = USOS + 1 WHERE CODIGO = p_cupom;

                UPDATE PEDIDO
                SET    DESCONTO     = ROUND(VALOR_PRODUTOS * v_percentual / 100, 2),
                       CODIGO_CUPOM = p_cupom
                WHERE  ID_PEDIDO = v_id_pedido;

                SET v_msg_cupom = CONCAT('Cupom ', p_cupom, ' aplicado (', v_percentual, '%).');
            END bloco_cupom;
        END IF;

    COMMIT;

    
    SELECT P.ID_PEDIDO,
           C.NOME                          AS CLIENTE,
           PR.DESCRICAO                    AS PRODUTO,
           I.QTDE,
           I.LOCAL_SAIDA,
           P.VALOR_PRODUTOS,
           P.DESCONTO,
           P.VALOR_PRODUTOS - P.DESCONTO   AS VALOR_FINAL,
           v_msg_cupom                     AS CUPOM
    FROM   PEDIDO P
    JOIN   CLIENTE     C  ON C.ID_CLIENTE  = P.ID_CLIENTE
    JOIN   ITEM_PEDIDO I  ON I.ID_PEDIDO   = P.ID_PEDIDO
    JOIN   PRODUTO     PR ON PR.ID_PRODUTO = I.ID_PRODUTO
    WHERE  P.ID_PEDIDO = v_id_pedido;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `universidade`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `universidade` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `universidade`;

--
-- Table structure for table `aluno`
--

DROP TABLE IF EXISTS `aluno`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `aluno` (
  `id_aluno` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `data_ingresso` date NOT NULL,
  `id_curso` int NOT NULL,
  PRIMARY KEY (`id_aluno`),
  UNIQUE KEY `email` (`email`),
  KEY `fk_aluno_curso` (`id_curso`),
  CONSTRAINT `fk_aluno_curso` FOREIGN KEY (`id_curso`) REFERENCES `curso` (`id_curso`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `aluno`
--

LOCK TABLES `aluno` WRITE;
/*!40000 ALTER TABLE `aluno` DISABLE KEYS */;
INSERT INTO `aluno` VALUES (1,'Beatriz Moura','beatriz.moura@uni.edu','2025-02-10',1),(2,'Caio Fernandes','caio.fernandes@uni.edu','2025-02-10',2),(3,'Daniela Prado','daniela.prado@uni.edu','2026-02-09',2),(5,'FÃ¡bio Teixeira','fabio.teixeira@uni.edu','2026-11-29',2);
/*!40000 ALTER TABLE `aluno` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `curso`
--

DROP TABLE IF EXISTS `curso`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `curso` (
  `id_curso` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(80) NOT NULL,
  PRIMARY KEY (`id_curso`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `curso`
--

LOCK TABLES `curso` WRITE;
/*!40000 ALTER TABLE `curso` DISABLE KEYS */;
INSERT INTO `curso` VALUES (1,'CiÃªncia da ComputaÃ§Ã£o'),(3,'Engenharia de ProduÃ§Ã£o'),(2,'Sistemas de InformaÃ§Ã£o');
/*!40000 ALTER TABLE `curso` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `disciplina`
--

DROP TABLE IF EXISTS `disciplina`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `disciplina` (
  `id_disciplina` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(80) NOT NULL,
  `carga_horaria` int NOT NULL,
  `id_curso` int NOT NULL,
  PRIMARY KEY (`id_disciplina`),
  KEY `fk_disciplina_curso` (`id_curso`),
  CONSTRAINT `fk_disciplina_curso` FOREIGN KEY (`id_curso`) REFERENCES `curso` (`id_curso`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `disciplina`
--

LOCK TABLES `disciplina` WRITE;
/*!40000 ALTER TABLE `disciplina` DISABLE KEYS */;
INSERT INTO `disciplina` VALUES (1,'Banco de Dados I',80,1),(2,'Algoritmos',80,1),(3,'GestÃ£o de Projetos',60,2),(4,'Pesquisa Operacional',60,3);
/*!40000 ALTER TABLE `disciplina` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `matricula`
--

DROP TABLE IF EXISTS `matricula`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `matricula` (
  `id_aluno` int NOT NULL,
  `id_disciplina` int NOT NULL,
  `semestre` char(6) NOT NULL,
  `nota` decimal(4,2) DEFAULT NULL,
  PRIMARY KEY (`id_aluno`,`id_disciplina`,`semestre`),
  KEY `fk_matricula_disciplina` (`id_disciplina`),
  CONSTRAINT `fk_matricula_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `aluno` (`id_aluno`) ON DELETE CASCADE,
  CONSTRAINT `fk_matricula_disciplina` FOREIGN KEY (`id_disciplina`) REFERENCES `disciplina` (`id_disciplina`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `matricula`
--

LOCK TABLES `matricula` WRITE;
/*!40000 ALTER TABLE `matricula` DISABLE KEYS */;
INSERT INTO `matricula` VALUES (1,1,'2026-1',8.50),(1,2,'2026-1',7.00),(2,3,'2026-1',9.00),(3,1,'2026-2',NULL);
/*!40000 ALTER TABLE `matricula` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'universidade'
--

--
-- Dumping routines for database 'universidade'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_aluno` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_aluno`(
    IN p_acao           TINYINT,
    IN p_id_aluno       INT,
    IN p_nome           VARCHAR(100),
    IN p_email          VARCHAR(100),
    IN p_data_ingresso  DATE,
    IN p_id_curso       INT
)
BEGIN
    
    IF p_acao IN (3, 4)
       AND NOT EXISTS (SELECT 1 FROM aluno WHERE id_aluno = p_id_aluno) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Aluno não encontrado.';
    END IF;

    CASE p_acao

        
        WHEN 1 THEN
            SELECT a.id_aluno,
                   a.nome,
                   a.email,
                   a.data_ingresso,
                   c.nome  AS curso
            FROM   aluno a
            JOIN   curso c ON c.id_curso = a.id_curso
            WHERE  p_id_aluno IS NULL OR a.id_aluno = p_id_aluno
            ORDER  BY a.nome;

        
        WHEN 2 THEN
            IF p_nome IS NULL OR p_email IS NULL OR p_id_curso IS NULL THEN
                SIGNAL SQLSTATE '45000'
                    SET MESSAGE_TEXT = 'Para inserir, informe nome, e-mail e curso.';
            END IF;

            INSERT INTO aluno (nome, email, data_ingresso, id_curso)
            VALUES (p_nome, p_email, COALESCE(p_data_ingresso, CURDATE()), p_id_curso);

            SELECT LAST_INSERT_ID() AS id_aluno_criado,
                   'Aluno inserido.' AS mensagem;

        
        WHEN 3 THEN
            
            UPDATE aluno
            SET    nome          = COALESCE(p_nome,          nome),
                   email         = COALESCE(p_email,         email),
                   data_ingresso = COALESCE(p_data_ingresso, data_ingresso),
                   id_curso      = COALESCE(p_id_curso,      id_curso)
            WHERE  id_aluno = p_id_aluno;

            SELECT p_id_aluno AS id_aluno, 'Aluno atualizado.' AS mensagem;

        
        WHEN 4 THEN
            DELETE FROM aluno WHERE id_aluno = p_id_aluno;   

            SELECT p_id_aluno AS id_aluno, 'Aluno removido.' AS mensagem;

        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Ação inválida. Use 1 (select), 2 (insert), 3 (update) ou 4 (delete).';
    END CASE;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `company`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `company` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `company`;

--
-- Table structure for table `department`
--

DROP TABLE IF EXISTS `department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `department` (
  `Dname` varchar(15) NOT NULL,
  `Dnumber` int NOT NULL,
  `Mgr_ssn` char(9) NOT NULL,
  `Mgr_start_date` date DEFAULT NULL,
  `Dept_create_date` date DEFAULT NULL,
  PRIMARY KEY (`Dnumber`),
  UNIQUE KEY `uk_department` (`Dname`),
  KEY `fk_department_mgr` (`Mgr_ssn`),
  CONSTRAINT `fk_department_mgr` FOREIGN KEY (`Mgr_ssn`) REFERENCES `employee` (`Ssn`) ON UPDATE CASCADE,
  CONSTRAINT `chk_date_dept` CHECK ((`Dept_create_date` < `Mgr_start_date`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `department`
--

LOCK TABLES `department` WRITE;
/*!40000 ALTER TABLE `department` DISABLE KEYS */;
INSERT INTO `department` VALUES ('Headquarters',1,'888665555','1981-06-19','1980-06-19'),('Administration',4,'987654321','1995-01-01','1994-01-01'),('Research',5,'333445555','1988-05-22','1986-05-22');
/*!40000 ALTER TABLE `department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dependent`
--

DROP TABLE IF EXISTS `dependent`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dependent` (
  `Essn` char(9) NOT NULL,
  `Dependent_name` varchar(15) NOT NULL,
  `Sex` char(1) DEFAULT NULL,
  `Bdate` date DEFAULT NULL,
  `Relationship` varchar(8) DEFAULT NULL,
  PRIMARY KEY (`Essn`,`Dependent_name`),
  CONSTRAINT `fk_dependent_emp` FOREIGN KEY (`Essn`) REFERENCES `employee` (`Ssn`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dependent`
--

LOCK TABLES `dependent` WRITE;
/*!40000 ALTER TABLE `dependent` DISABLE KEYS */;
INSERT INTO `dependent` VALUES ('123456789','Alice','F','1988-12-30','Daughter'),('123456789','Elizabeth','F','1967-05-05','Spouse'),('123456789','Michael','M','1988-01-04','Son'),('333445555','Alice','F','1986-04-05','Daughter'),('333445555','Joy','F','1958-05-03','Spouse'),('333445555','Theodore','M','1983-10-25','Son'),('987654321','Abner','M','1942-02-28','Spouse');
/*!40000 ALTER TABLE `dependent` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dept_locations`
--

DROP TABLE IF EXISTS `dept_locations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dept_locations` (
  `Dnumber` int NOT NULL,
  `Dlocation` varchar(15) NOT NULL,
  PRIMARY KEY (`Dnumber`,`Dlocation`),
  KEY `idx_dept_locations_cidade` (`Dlocation`,`Dnumber`),
  CONSTRAINT `fk_dept_locations` FOREIGN KEY (`Dnumber`) REFERENCES `department` (`Dnumber`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dept_locations`
--

LOCK TABLES `dept_locations` WRITE;
/*!40000 ALTER TABLE `dept_locations` DISABLE KEYS */;
INSERT INTO `dept_locations` VALUES (1,'Houston'),(4,'Stafford'),(5,'Bellaire'),(5,'Houston'),(5,'Sugarland');
/*!40000 ALTER TABLE `dept_locations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employee`
--

DROP TABLE IF EXISTS `employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee` (
  `Fname` varchar(15) NOT NULL,
  `Minit` char(1) DEFAULT NULL,
  `Lname` varchar(15) NOT NULL,
  `Ssn` char(9) NOT NULL,
  `Bdate` date DEFAULT NULL,
  `Address` varchar(50) DEFAULT NULL,
  `Sex` char(1) DEFAULT NULL,
  `Salary` decimal(10,2) DEFAULT NULL,
  `Super_ssn` char(9) DEFAULT NULL,
  `Dno` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`Ssn`),
  KEY `fk_employee_super` (`Super_ssn`),
  KEY `idx_employee_dept_nome` (`Dno`,`Lname`,`Fname`),
  CONSTRAINT `fk_employee_dept` FOREIGN KEY (`Dno`) REFERENCES `department` (`Dnumber`) ON UPDATE CASCADE,
  CONSTRAINT `fk_employee_super` FOREIGN KEY (`Super_ssn`) REFERENCES `employee` (`Ssn`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_salary_employee` CHECK ((`Salary` > 2000.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee`
--

LOCK TABLES `employee` WRITE;
/*!40000 ALTER TABLE `employee` DISABLE KEYS */;
INSERT INTO `employee` VALUES ('Laura','M','Diaz','111222333','1985-04-12','120 Main, Sugarland, TX','F',32000.00,'333445555',5),('John','B','Smith','123456789','1965-01-09','731 Fondren, Houston, TX','M',30000.00,'333445555',5),('Franklin','T','Wong','333445555','1955-12-08','638 Voss, Houston, TX','M',40000.00,'888665555',5),('Peter','R','Hall','444555666','1990-08-03','77 Lake, Stafford, TX','M',27000.00,'987654321',4),('Joyce','A','English','453453453','1972-07-31','5631 Rice, Houston, TX','F',25000.00,'333445555',5),('Ramesh','K','Narayan','666884444','1962-09-15','975 Fire Oak, Humble, TX','M',38000.00,'333445555',5),('James','E','Borg','888665555','1937-11-10','450 Stone, Houston, TX','M',55000.00,NULL,1),('Jennifer','S','Wallace','987654321','1941-06-20','291 Berry, Bellaire, TX','F',43000.00,'888665555',4),('Ahmad','V','Jabbar','987987987','1969-03-29','980 Dallas, Houston, TX','M',25000.00,'987654321',4),('Alicia','J','Zelaya','999887777','1968-01-19','3321 Castle, Spring, TX','F',25000.00,'987654321',4);
/*!40000 ALTER TABLE `employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `project`
--

DROP TABLE IF EXISTS `project`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `project` (
  `Pname` varchar(15) NOT NULL,
  `Pnumber` int NOT NULL,
  `Plocation` varchar(15) DEFAULT NULL,
  `Dnum` int NOT NULL,
  PRIMARY KEY (`Pnumber`),
  UNIQUE KEY `uk_project` (`Pname`),
  KEY `fk_project_dept` (`Dnum`),
  CONSTRAINT `fk_project_dept` FOREIGN KEY (`Dnum`) REFERENCES `department` (`Dnumber`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `project`
--

LOCK TABLES `project` WRITE;
/*!40000 ALTER TABLE `project` DISABLE KEYS */;
INSERT INTO `project` VALUES ('ProductX',1,'Bellaire',5),('ProductY',2,'Sugarland',5),('ProductZ',3,'Houston',5),('Computerization',10,'Stafford',4),('Reorganization',20,'Houston',1),('Newbenefits',30,'Stafford',4);
/*!40000 ALTER TABLE `project` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vw_departamentos_gerentes`
--

DROP TABLE IF EXISTS `vw_departamentos_gerentes`;
/*!50001 DROP VIEW IF EXISTS `vw_departamentos_gerentes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_departamentos_gerentes` AS SELECT 
 1 AS `num_departamento`,
 1 AS `departamento`,
 1 AS `gerente`,
 1 AS `ssn_gerente`,
 1 AS `gerente_desde`,
 1 AS `anos_na_gerencia`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_empregados_dependentes_gerentes`
--

DROP TABLE IF EXISTS `vw_empregados_dependentes_gerentes`;
/*!50001 DROP VIEW IF EXISTS `vw_empregados_dependentes_gerentes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_empregados_dependentes_gerentes` AS SELECT 
 1 AS `empregado`,
 1 AS `qtd_dependentes`,
 1 AS `eh_gerente`,
 1 AS `departamento_gerenciado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_empregados_por_depto_local`
--

DROP TABLE IF EXISTS `vw_empregados_por_depto_local`;
/*!50001 DROP VIEW IF EXISTS `vw_empregados_por_depto_local`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_empregados_por_depto_local` AS SELECT 
 1 AS `departamento`,
 1 AS `localidade`,
 1 AS `qtd_empregados`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_empregados_projetos`
--

DROP TABLE IF EXISTS `vw_empregados_projetos`;
/*!50001 DROP VIEW IF EXISTS `vw_empregados_projetos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_empregados_projetos` AS SELECT 
 1 AS `empregado`,
 1 AS `projeto`,
 1 AS `horas_semanais`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_projetos_departamentos_gerentes`
--

DROP TABLE IF EXISTS `vw_projetos_departamentos_gerentes`;
/*!50001 DROP VIEW IF EXISTS `vw_projetos_departamentos_gerentes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_projetos_departamentos_gerentes` AS SELECT 
 1 AS `projeto`,
 1 AS `local_projeto`,
 1 AS `departamento`,
 1 AS `gerente`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_projetos_mais_empregados`
--

DROP TABLE IF EXISTS `vw_projetos_mais_empregados`;
/*!50001 DROP VIEW IF EXISTS `vw_projetos_mais_empregados`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_projetos_mais_empregados` AS SELECT 
 1 AS `posicao`,
 1 AS `projeto`,
 1 AS `local_projeto`,
 1 AS `qtd_empregados`,
 1 AS `horas_semanais`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `works_on`
--

DROP TABLE IF EXISTS `works_on`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `works_on` (
  `Essn` char(9) NOT NULL,
  `Pno` int NOT NULL,
  `Hours` decimal(3,1) NOT NULL,
  PRIMARY KEY (`Essn`,`Pno`),
  KEY `fk_works_on_proj` (`Pno`),
  CONSTRAINT `fk_works_on_emp` FOREIGN KEY (`Essn`) REFERENCES `employee` (`Ssn`),
  CONSTRAINT `fk_works_on_proj` FOREIGN KEY (`Pno`) REFERENCES `project` (`Pnumber`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `works_on`
--

LOCK TABLES `works_on` WRITE;
/*!40000 ALTER TABLE `works_on` DISABLE KEYS */;
INSERT INTO `works_on` VALUES ('111222333',1,40.0),('123456789',1,32.5),('123456789',2,7.5),('333445555',2,10.0),('333445555',3,10.0),('333445555',10,10.0),('333445555',20,10.0),('444555666',30,40.0),('453453453',1,20.0),('453453453',2,20.0),('666884444',3,40.0),('888665555',20,0.0),('987654321',20,15.0),('987654321',30,20.0),('987987987',10,35.0),('987987987',30,5.0),('999887777',10,10.0),('999887777',30,30.0);
/*!40000 ALTER TABLE `works_on` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'company'
--

--
-- Dumping routines for database 'company'
--

--
-- Current Database: `ecommerce`
--

USE `ecommerce`;

--
-- Current Database: `universidade`
--

USE `universidade`;

--
-- Current Database: `company`
--

USE `company`;

--
-- Final view structure for view `vw_departamentos_gerentes`
--

/*!50001 DROP VIEW IF EXISTS `vw_departamentos_gerentes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_departamentos_gerentes` AS select `d`.`Dnumber` AS `num_departamento`,`d`.`Dname` AS `departamento`,concat(`g`.`Fname`,' ',`g`.`Lname`) AS `gerente`,`g`.`Ssn` AS `ssn_gerente`,`d`.`Mgr_start_date` AS `gerente_desde`,timestampdiff(YEAR,`d`.`Mgr_start_date`,curdate()) AS `anos_na_gerencia` from (`department` `d` join `employee` `g` on((`g`.`Ssn` = `d`.`Mgr_ssn`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_empregados_dependentes_gerentes`
--

/*!50001 DROP VIEW IF EXISTS `vw_empregados_dependentes_gerentes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_empregados_dependentes_gerentes` AS select concat(`e`.`Fname`,' ',`e`.`Lname`) AS `empregado`,`dep`.`qtd` AS `qtd_dependentes`,(case when (`d`.`Dnumber` is not null) then 'Sim' else 'Não' end) AS `eh_gerente`,`d`.`Dname` AS `departamento_gerenciado` from ((`employee` `e` join (select `dependent`.`Essn` AS `Essn`,count(0) AS `qtd` from `dependent` group by `dependent`.`Essn`) `dep` on((`dep`.`Essn` = `e`.`Ssn`))) left join `department` `d` on((`d`.`Mgr_ssn` = `e`.`Ssn`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_empregados_por_depto_local`
--

/*!50001 DROP VIEW IF EXISTS `vw_empregados_por_depto_local`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_empregados_por_depto_local` AS select `d`.`Dname` AS `departamento`,`l`.`Dlocation` AS `localidade`,coalesce(`e`.`qtd`,0) AS `qtd_empregados` from ((`department` `d` join `dept_locations` `l` on((`l`.`Dnumber` = `d`.`Dnumber`))) left join (select `employee`.`Dno` AS `Dno`,count(0) AS `qtd` from `employee` group by `employee`.`Dno`) `e` on((`e`.`Dno` = `d`.`Dnumber`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_empregados_projetos`
--

/*!50001 DROP VIEW IF EXISTS `vw_empregados_projetos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_empregados_projetos` AS select concat(`e`.`Fname`,' ',`e`.`Lname`) AS `empregado`,`p`.`Pname` AS `projeto`,`w`.`Hours` AS `horas_semanais` from ((`employee` `e` join `works_on` `w` on((`w`.`Essn` = `e`.`Ssn`))) join `project` `p` on((`p`.`Pnumber` = `w`.`Pno`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_projetos_departamentos_gerentes`
--

/*!50001 DROP VIEW IF EXISTS `vw_projetos_departamentos_gerentes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_projetos_departamentos_gerentes` AS select `p`.`Pname` AS `projeto`,`p`.`Plocation` AS `local_projeto`,`d`.`Dname` AS `departamento`,concat(`g`.`Fname`,' ',`g`.`Lname`) AS `gerente` from ((`project` `p` join `department` `d` on((`d`.`Dnumber` = `p`.`Dnum`))) join `employee` `g` on((`g`.`Ssn` = `d`.`Mgr_ssn`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_projetos_mais_empregados`
--

/*!50001 DROP VIEW IF EXISTS `vw_projetos_mais_empregados`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_projetos_mais_empregados` AS select rank() OVER (ORDER BY count(`w`.`Essn`) desc )  AS `posicao`,`p`.`Pname` AS `projeto`,`p`.`Plocation` AS `local_projeto`,count(`w`.`Essn`) AS `qtd_empregados`,coalesce(sum(`w`.`Hours`),0) AS `horas_semanais` from (`project` `p` left join `works_on` `w` on((`w`.`Pno` = `p`.`Pnumber`))) group by `p`.`Pnumber`,`p`.`Pname`,`p`.`Plocation` order by `qtd_empregados` desc,`p`.`Pname` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 18:17:08
