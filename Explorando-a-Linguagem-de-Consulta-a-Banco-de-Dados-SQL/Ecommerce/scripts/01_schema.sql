/* =====================================================================
   E-COMMERCE — 01. CRIAÇÃO DO ESQUEMA (DDL)
   ---------------------------------------------------------------------
   SGBD: Microsoft SQL Server (T-SQL)

   Refinamentos do desafio aplicados sobre o DER original:
     1. Cliente PF ou PJ  -> CPF/CNPJ na tabela CLIENTE, com CHECK que
                             impede ter os dois (ou nenhum).
     2. Pagamento         -> CLIENTE_PAG permite vários métodos por
                             cliente, e o PEDIDO só pode usar um método
                             que o próprio cliente cadastrou (FK composta).
     3. Entrega           -> nova tabela ENTREGA (1:1 com PEDIDO) com
                             status e código de rastreio.
   Extra para as perguntas do desafio:
     4. VENDEDOR (terceiro) + PRODUTO_VENDEDOR, para responder
        "algum vendedor também é fornecedor?".
   ===================================================================== */

IF DB_ID('ECOMMERCE') IS NULL
    CREATE DATABASE ECOMMERCE;
GO

USE ECOMMERCE;
GO


/* ---------------------------------------------------------------------
   LIMPEZA — ordem inversa da criação (quem tem FK sai primeiro)
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS ENTREGA;
DROP TABLE IF EXISTS CARRINHO;
DROP TABLE IF EXISTS PEDIDO;
DROP TABLE IF EXISTS CLIENTE_PAG;
DROP TABLE IF EXISTS PRODUTO_VENDEDOR;
DROP TABLE IF EXISTS PRODUTO_FORNECEDOR;
DROP TABLE IF EXISTS ESTOQUE;
DROP TABLE IF EXISTS VENDEDOR;
DROP TABLE IF EXISTS METODO_PAGAMENTO;
DROP TABLE IF EXISTS FORNECEDOR;
DROP TABLE IF EXISTS CLIENTE;
DROP TABLE IF EXISTS PRODUTO;
GO


/* =====================================================================
   ENTIDADES INDEPENDENTES
   ===================================================================== */

-- PRODUTO: catálogo da loja
CREATE TABLE PRODUTO (
    ID_PRODUTO   INT IDENTITY(1,1) NOT NULL,
    DESCRICAO    VARCHAR(150)      NOT NULL,
    CATEGORIA    VARCHAR(50)       NOT NULL,
    VALOR        DECIMAL(10,2)     NOT NULL,   -- preço de tabela atual

    CONSTRAINT PK_PRODUTO        PRIMARY KEY (ID_PRODUTO),
    CONSTRAINT CK_PRODUTO_VALOR  CHECK (VALOR >= 0)
);

-- CLIENTE: [REFINAMENTO 1] uma conta é PF ou PJ, nunca as duas.
-- Mapeamento da especialização (EER) em TABELA ÚNICA:
--   TIPO_CLIENTE é o discriminador, e o CHECK garante que:
--     PF -> tem CPF e NÃO tem CNPJ
--     PJ -> tem CNPJ e NÃO tem CPF
CREATE TABLE CLIENTE (
    ID_CLIENTE    INT IDENTITY(1,1) NOT NULL,
    NOME          VARCHAR(150)      NOT NULL,   -- nome (PF) ou razão social (PJ)
    TIPO_CLIENTE  CHAR(2)           NOT NULL,
    CPF           CHAR(11)          NULL,
    CNPJ          CHAR(14)          NULL,
    ENDERECO      VARCHAR(200)      NOT NULL,

    CONSTRAINT PK_CLIENTE       PRIMARY KEY (ID_CLIENTE),
    CONSTRAINT CK_CLIENTE_TIPO  CHECK (TIPO_CLIENTE IN ('PF', 'PJ')),
    CONSTRAINT CK_CLIENTE_DOC   CHECK (
           (TIPO_CLIENTE = 'PF' AND CPF  IS NOT NULL AND CNPJ IS NULL)
        OR (TIPO_CLIENTE = 'PJ' AND CNPJ IS NOT NULL AND CPF  IS NULL)
    )
);
-- UNIQUE comum no SQL Server aceita só UM NULL. Como vários clientes PJ
-- têm CPF NULL (e vários PF têm CNPJ NULL), usamos índice único FILTRADO:
CREATE UNIQUE INDEX UX_CLIENTE_CPF  ON CLIENTE (CPF)  WHERE CPF  IS NOT NULL;
CREATE UNIQUE INDEX UX_CLIENTE_CNPJ ON CLIENTE (CNPJ) WHERE CNPJ IS NOT NULL;

-- FORNECEDOR: quem abastece a loja
CREATE TABLE FORNECEDOR (
    ID_FORNECEDOR  INT IDENTITY(1,1) NOT NULL,
    RAZAO_SOCIAL   VARCHAR(150)      NOT NULL,
    ENDERECO       VARCHAR(200)      NOT NULL,
    CNPJ           CHAR(14)          NOT NULL,

    CONSTRAINT PK_FORNECEDOR       PRIMARY KEY (ID_FORNECEDOR),
    CONSTRAINT UQ_FORNECEDOR_CNPJ  UNIQUE (CNPJ)
);

-- VENDEDOR: terceiros que vendem pela plataforma (marketplace).
-- Pode ser PF ou PJ, com a mesma regra do cliente.
CREATE TABLE VENDEDOR (
    ID_VENDEDOR   INT IDENTITY(1,1) NOT NULL,
    RAZAO_SOCIAL  VARCHAR(150)      NOT NULL,
    CNPJ          CHAR(14)          NULL,
    CPF           CHAR(11)          NULL,
    LOCAL         VARCHAR(100)      NOT NULL,

    CONSTRAINT PK_VENDEDOR      PRIMARY KEY (ID_VENDEDOR),
    CONSTRAINT CK_VENDEDOR_DOC  CHECK (
           (CNPJ IS NOT NULL AND CPF IS NULL)
        OR (CPF  IS NOT NULL AND CNPJ IS NULL)
    )
);
CREATE UNIQUE INDEX UX_VENDEDOR_CNPJ ON VENDEDOR (CNPJ) WHERE CNPJ IS NOT NULL;
CREATE UNIQUE INDEX UX_VENDEDOR_CPF  ON VENDEDOR (CPF)  WHERE CPF  IS NOT NULL;

-- METODO_PAGAMENTO: formas aceitas pela loja
CREATE TABLE METODO_PAGAMENTO (
    PAG_ID    INT IDENTITY(1,1) NOT NULL,
    TIPO_PAG  VARCHAR(30)       NOT NULL,

    CONSTRAINT PK_METODO_PAGAMENTO  PRIMARY KEY (PAG_ID),
    CONSTRAINT UQ_METODO_PAG_TIPO   UNIQUE (TIPO_PAG)
);
GO


/* =====================================================================
   ENTIDADES DEPENDENTES E ASSOCIATIVAS
   ===================================================================== */

-- ESTOQUE: um produto pode estar em vários locais (1:N)
CREATE TABLE ESTOQUE (
    ID_ESTOQUE    INT IDENTITY(1,1) NOT NULL,
    LOCAL         VARCHAR(100)      NOT NULL,
    ID_PRODUTO    INT               NOT NULL,
    QTDE_ESTOQUE  INT               NOT NULL DEFAULT 0,

    CONSTRAINT PK_ESTOQUE            PRIMARY KEY (ID_ESTOQUE),
    CONSTRAINT FK_ESTOQUE_PRODUTO    FOREIGN KEY (ID_PRODUTO)
                                     REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT CK_ESTOQUE_QTDE       CHECK (QTDE_ESTOQUE >= 0),
    CONSTRAINT UQ_ESTOQUE_LOCAL_PROD UNIQUE (LOCAL, ID_PRODUTO)
);

-- PRODUTO_FORNECEDOR: N:N produto x fornecedor
CREATE TABLE PRODUTO_FORNECEDOR (
    UniqueID       INT IDENTITY(1,1) NOT NULL,
    ID_PRODUTO     INT               NOT NULL,
    ID_FORNECEDOR  INT               NOT NULL,

    CONSTRAINT PK_PRODUTO_FORNECEDOR  PRIMARY KEY (UniqueID),
    CONSTRAINT FK_PF_PRODUTO          FOREIGN KEY (ID_PRODUTO)
                                      REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT FK_PF_FORNECEDOR       FOREIGN KEY (ID_FORNECEDOR)
                                      REFERENCES FORNECEDOR (ID_FORNECEDOR),
    CONSTRAINT UQ_PF_PAR              UNIQUE (ID_PRODUTO, ID_FORNECEDOR)
);

-- PRODUTO_VENDEDOR: N:N produto x vendedor terceiro, com a quantidade
-- que o vendedor tem disponível
CREATE TABLE PRODUTO_VENDEDOR (
    UniqueID     INT IDENTITY(1,1) NOT NULL,
    ID_PRODUTO   INT               NOT NULL,
    ID_VENDEDOR  INT               NOT NULL,
    QTD_PRODUTO  INT               NOT NULL DEFAULT 1,

    CONSTRAINT PK_PRODUTO_VENDEDOR  PRIMARY KEY (UniqueID),
    CONSTRAINT FK_PV_PRODUTO        FOREIGN KEY (ID_PRODUTO)
                                    REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT FK_PV_VENDEDOR       FOREIGN KEY (ID_VENDEDOR)
                                    REFERENCES VENDEDOR (ID_VENDEDOR),
    CONSTRAINT UQ_PV_PAR            UNIQUE (ID_PRODUTO, ID_VENDEDOR),
    CONSTRAINT CK_PV_QTD            CHECK (QTD_PRODUTO >= 0)
);

-- CLIENTE_PAG: [REFINAMENTO 2] um cliente pode cadastrar várias formas
-- de pagamento (N:N cliente x método)
CREATE TABLE CLIENTE_PAG (
    UniqueID    INT IDENTITY(1,1) NOT NULL,
    ID_CLIENTE  INT               NOT NULL,
    PAG_ID      INT               NOT NULL,

    CONSTRAINT PK_CLIENTE_PAG    PRIMARY KEY (UniqueID),
    CONSTRAINT FK_CP_CLIENTE     FOREIGN KEY (ID_CLIENTE)
                                 REFERENCES CLIENTE (ID_CLIENTE),
    CONSTRAINT FK_CP_METODO_PAG  FOREIGN KEY (PAG_ID)
                                 REFERENCES METODO_PAGAMENTO (PAG_ID),
    -- além de evitar duplicidade, esta UNIQUE é o alvo da FK composta do PEDIDO
    CONSTRAINT UQ_CP_PAR         UNIQUE (ID_CLIENTE, PAG_ID)
);
GO

-- PEDIDO: um cliente faz vários pedidos (1:N).
-- [REFINAMENTO 2] PAG_ID indica com qual método o pedido foi pago.
-- A FK composta (ID_CLIENTE, PAG_ID) -> CLIENTE_PAG garante que o pedido
-- só use um método que ESTE cliente tem cadastrado.
-- PAG_ID aceita NULL enquanto o pedido está ABERTO (ainda não pago).
-- com NULL, o SQL Server não verifica a FK composta.
CREATE TABLE PEDIDO (
    ID_PEDIDO      INT IDENTITY(1,1) NOT NULL,
    STATUS_PEDIDO  VARCHAR(20)       NOT NULL DEFAULT 'ABERTO',
    ENDERECO       VARCHAR(200)      NOT NULL,   -- endereço de entrega
    ID_CLIENTE     INT               NOT NULL,
    PAG_ID         INT               NULL,
    DATA_PEDIDO    DATETIME2(0)      NOT NULL DEFAULT SYSDATETIME(),
    VALOR_FRETE    DECIMAL(10,2)     NOT NULL DEFAULT 0,

    CONSTRAINT PK_PEDIDO            PRIMARY KEY (ID_PEDIDO),
    CONSTRAINT FK_PEDIDO_CLIENTE    FOREIGN KEY (ID_CLIENTE)
                                    REFERENCES CLIENTE (ID_CLIENTE),
    CONSTRAINT FK_PEDIDO_CLIENTE_PAG FOREIGN KEY (ID_CLIENTE, PAG_ID)
                                    REFERENCES CLIENTE_PAG (ID_CLIENTE, PAG_ID),
    CONSTRAINT CK_PEDIDO_STATUS     CHECK (STATUS_PEDIDO IN
        ('ABERTO', 'PAGO', 'CONCLUIDO', 'CANCELADO')),
    CONSTRAINT CK_PEDIDO_FRETE      CHECK (VALOR_FRETE >= 0)
);

-- CARRINHO: itens do pedido (N:N produto x pedido).
-- VALOR_UNITARIO "congela" o preço na hora da compra. Se o preço do
-- produto mudar depois, os pedidos antigos não mudam junto.
-- ID_PEDIDO NULL = item ainda no carrinho, sem pedido fechado.
CREATE TABLE CARRINHO (
    ID_CARRINHO     INT IDENTITY(1,1) NOT NULL,
    ID_PRODUTO      INT               NOT NULL,
    ID_PEDIDO       INT               NULL,
    ID_CLIENTE      INT               NOT NULL,
    QTD_PRODUTO     INT               NOT NULL DEFAULT 1,
    VALOR_UNITARIO  DECIMAL(10,2)     NOT NULL,

    CONSTRAINT PK_CARRINHO          PRIMARY KEY (ID_CARRINHO),
    CONSTRAINT FK_CARRINHO_PRODUTO  FOREIGN KEY (ID_PRODUTO)
                                    REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT FK_CARRINHO_PEDIDO   FOREIGN KEY (ID_PEDIDO)
                                    REFERENCES PEDIDO (ID_PEDIDO),
    CONSTRAINT FK_CARRINHO_CLIENTE  FOREIGN KEY (ID_CLIENTE)
                                    REFERENCES CLIENTE (ID_CLIENTE),
    CONSTRAINT CK_CARRINHO_QTD      CHECK (QTD_PRODUTO > 0),
    CONSTRAINT CK_CARRINHO_VALOR    CHECK (VALOR_UNITARIO >= 0)
);

-- ENTREGA: [REFINAMENTO 3] status e código de rastreio.
-- 1:1 com PEDIDO (UNIQUE em ID_PEDIDO): cada pedido tem no máximo uma entrega.
CREATE TABLE ENTREGA (
    ID_ENTREGA       INT IDENTITY(1,1) NOT NULL,
    ID_PEDIDO        INT               NOT NULL,
    STATUS_ENTREGA   VARCHAR(20)       NOT NULL DEFAULT 'AGUARDANDO_ENVIO',
    CODIGO_RASTREIO  VARCHAR(30)       NULL,
    DATA_ENVIO       DATE              NULL,
    DATA_ENTREGA     DATE              NULL,

    CONSTRAINT PK_ENTREGA         PRIMARY KEY (ID_ENTREGA),
    CONSTRAINT FK_ENTREGA_PEDIDO  FOREIGN KEY (ID_PEDIDO)
                                  REFERENCES PEDIDO (ID_PEDIDO),
    CONSTRAINT UQ_ENTREGA_PEDIDO  UNIQUE (ID_PEDIDO),
    CONSTRAINT CK_ENTREGA_STATUS  CHECK (STATUS_ENTREGA IN
        ('AGUARDANDO_ENVIO', 'EM_TRANSITO', 'ENTREGUE', 'DEVOLVIDO')),
    -- depois que sai do depósito, o rastreio é obrigatório
    CONSTRAINT CK_ENTREGA_RASTREIO CHECK (
        STATUS_ENTREGA = 'AGUARDANDO_ENVIO' OR CODIGO_RASTREIO IS NOT NULL
    ),
    CONSTRAINT CK_ENTREGA_DATAS   CHECK (DATA_ENTREGA IS NULL OR DATA_ENTREGA >= DATA_ENVIO)
);
CREATE UNIQUE INDEX UX_ENTREGA_RASTREIO ON ENTREGA (CODIGO_RASTREIO)
    WHERE CODIGO_RASTREIO IS NOT NULL;
GO
