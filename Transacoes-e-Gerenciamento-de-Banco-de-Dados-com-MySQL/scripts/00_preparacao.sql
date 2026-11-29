/* =====================================================================
   E-COMMERCE — 00. PREPARAÇÃO
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46)

   Pré-requisito: o banco "ecommerce" do módulo anterior, criado por:
     ../../Tecnicas-Avancadas-em-Banco-de-Dados-com-MySQL/Parte2-Procedures/scripts/02_ecommerce.sql
     ../../Tecnicas-Avancadas-em-Banco-de-Dados-com-MySQL/Triggers-Ecommerce/scripts/01_triggers_ecommerce.sql
   (tabelas PRODUTO, ESTOQUE, CLIENTE, COLABORADOR...)

   Este script acrescenta o que falta para registrar vendas:
     CUPOM        cupons de desconto, com validade e limite de usos
     PEDIDO       cabeçalho do pedido
     ITEM_PEDIDO  produtos do pedido e de qual CD saíram

   Pode ser rodado de novo: tabelas com IF NOT EXISTS e cupons com
   INSERT IGNORE.
   ===================================================================== */
USE ecommerce;

CREATE TABLE IF NOT EXISTS CUPOM (
    CODIGO       VARCHAR(20)  PRIMARY KEY,
    PERCENTUAL   DECIMAL(5,2) NOT NULL,
    VALIDADE     DATE         NOT NULL,
    USOS         INT          NOT NULL DEFAULT 0,
    LIMITE_USOS  INT          NOT NULL,
    CONSTRAINT CK_CUPOM_PERCENTUAL CHECK (PERCENTUAL > 0 AND PERCENTUAL <= 50),
    -- é esta regra que barra um cupom esgotado na procedure (Parte 2)
    CONSTRAINT CK_CUPOM_USOS       CHECK (USOS <= LIMITE_USOS)
);

CREATE TABLE IF NOT EXISTS PEDIDO (
    ID_PEDIDO       INT AUTO_INCREMENT PRIMARY KEY,
    ID_CLIENTE      INT           NOT NULL,
    DATA_PEDIDO     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    STATUS          VARCHAR(15)   NOT NULL DEFAULT 'CONFIRMADO',
    VALOR_PRODUTOS  DECIMAL(10,2) NOT NULL,
    DESCONTO        DECIMAL(10,2) NOT NULL DEFAULT 0,
    CODIGO_CUPOM    VARCHAR(20)   NULL,
    CONSTRAINT FK_PEDIDO_CLIENTE FOREIGN KEY (ID_CLIENTE)   REFERENCES CLIENTE (ID_CLIENTE),
    CONSTRAINT FK_PEDIDO_CUPOM   FOREIGN KEY (CODIGO_CUPOM) REFERENCES CUPOM (CODIGO),
    CONSTRAINT CK_PEDIDO_STATUS  CHECK (STATUS IN ('CONFIRMADO', 'ENVIADO', 'ENTREGUE', 'CANCELADO'))
);

CREATE TABLE IF NOT EXISTS ITEM_PEDIDO (
    ID_PEDIDO       INT           NOT NULL,
    ID_PRODUTO      INT           NOT NULL,
    LOCAL_SAIDA     VARCHAR(100)  NOT NULL,   -- CD de onde a mercadoria saiu
    QTDE            INT           NOT NULL,
    VALOR_UNITARIO  DECIMAL(10,2) NOT NULL,   -- preço no momento da venda
    PRIMARY KEY (ID_PEDIDO, ID_PRODUTO),
    CONSTRAINT FK_ITEM_PEDIDO  FOREIGN KEY (ID_PEDIDO)  REFERENCES PEDIDO (ID_PEDIDO),
    CONSTRAINT FK_ITEM_PRODUTO FOREIGN KEY (ID_PRODUTO) REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT CK_ITEM_QTDE    CHECK (QTDE > 0)
);

-- Datas fixas e distantes, para o resultado dos testes não depender do dia
INSERT IGNORE INTO CUPOM (CODIGO, PERCENTUAL, VALIDADE, USOS, LIMITE_USOS) VALUES
    ('BEMVINDO10',    10.00, '2030-12-31', 0, 1000),  -- válido
    ('BLACKFRIDAY25', 25.00, '2025-11-30', 0, 500),   -- vencido
    ('VIP15',         15.00, '2030-12-31', 1, 1);     -- esgotado (já usado 1 de 1)

SELECT * FROM CUPOM;
