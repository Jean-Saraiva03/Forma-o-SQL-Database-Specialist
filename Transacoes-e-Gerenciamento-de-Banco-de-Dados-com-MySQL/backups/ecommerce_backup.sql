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
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 18:17:08
