/* =====================================================================
   OFICINA MECÂNICA — 01. CRIAÇÃO DO ESQUEMA (DDL)
   ---------------------------------------------------------------------
   SGBD: Microsoft SQL Server (T-SQL)

   Contexto: o cliente leva o veículo à oficina, uma EQUIPE de mecânicos
   avalia e abre uma ORDEM DE SERVIÇO (OS). A OS lista os SERVIÇOS
   (mão de obra, a partir de uma tabela de referência) e as PEÇAS
   usadas. O cliente autoriza, a equipe executa e a OS é concluída.

   Ajustes em relação ao DER conceitual:
     1. VEICULOS ganhou a FK ID_CLIENTE (o DER tinha a linha 1:N, mas
        não a coluna) e o campo PLACA, que identifica o carro.
     2. ORDEM_SERVICO ganhou a FK ID_VEICULO. O DER mostrava 1:1, mas
        o mesmo carro volta à oficina várias vezes: virou 1:N.
     3. O VALOR da OS deixou de ser armazenado: ele é DERIVADO da soma
        dos serviços + peças (calculado nas queries).
     4. DT_CONCLUSAO foi separada em DT_PREVISTA (prazo combinado com
        o cliente) e DT_CONCLUSAO (quando realmente terminou).
     5. As tabelas associativas guardam o VALOR praticado na OS, para
        que um reajuste na tabela de preços não altere OS antigas.
     6. PECA_CONSERTO ganhou DESCRICAO (o DER só tinha modelo e valor).
   ===================================================================== */

IF DB_ID('OFICINA') IS NULL
    CREATE DATABASE OFICINA;
GO

USE OFICINA;
GO


/* ---------------------------------------------------------------------
   LIMPEZA — ordem inversa da criação (quem tem FK sai primeiro)
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS ORDEM_PECAS;
DROP TABLE IF EXISTS SERVICOS_APLICADOS;
DROP TABLE IF EXISTS ORDEM_SERVICO;
DROP TABLE IF EXISTS EQUIPE_MECANICO;
DROP TABLE IF EXISTS VEICULOS;
DROP TABLE IF EXISTS PECA_CONSERTO;
DROP TABLE IF EXISTS SERVICOS;
DROP TABLE IF EXISTS EQUIPE;
DROP TABLE IF EXISTS MECANICO;
DROP TABLE IF EXISTS CLIENTE;
GO


/* =====================================================================
   ENTIDADES INDEPENDENTES
   ===================================================================== */

-- CLIENTE: dono do veículo
CREATE TABLE CLIENTE (
    ID_CLIENTE  INT IDENTITY(1,1) NOT NULL,
    NOME        VARCHAR(150)      NOT NULL,
    CPF         CHAR(11)          NOT NULL,
    TELEFONE    VARCHAR(15)       NULL,
    ENDERECO    VARCHAR(200)      NOT NULL,

    CONSTRAINT PK_CLIENTE      PRIMARY KEY (ID_CLIENTE),
    CONSTRAINT UQ_CLIENTE_CPF  UNIQUE (CPF)
);

-- MECANICO: cada mecânico tem código (ID), nome, endereço e especialidade
CREATE TABLE MECANICO (
    ID_MECANICO    INT IDENTITY(1,1) NOT NULL,
    NOME           VARCHAR(150)      NOT NULL,
    ENDERECO       VARCHAR(200)      NOT NULL,
    ESPECIALIDADE  VARCHAR(50)       NOT NULL,

    CONSTRAINT PK_MECANICO  PRIMARY KEY (ID_MECANICO)
);

-- EQUIPE: grupo de mecânicos que avalia e executa as OS
CREATE TABLE EQUIPE (
    ID_EQUIPE    INT IDENTITY(1,1) NOT NULL,
    NOME_EQUIPE  VARCHAR(50)       NOT NULL,

    CONSTRAINT PK_EQUIPE       PRIMARY KEY (ID_EQUIPE),
    CONSTRAINT UQ_EQUIPE_NOME  UNIQUE (NOME_EQUIPE)
);

-- SERVICOS: tabela de referência de mão de obra
CREATE TABLE SERVICOS (
    ID_SERVICO  INT IDENTITY(1,1) NOT NULL,
    TIPO        VARCHAR(10)       NOT NULL,   -- CONSERTO ou REVISAO
    DESCRICAO   VARCHAR(150)      NOT NULL,
    VALOR       DECIMAL(10,2)     NOT NULL,   -- valor de tabela atual

    CONSTRAINT PK_SERVICOS        PRIMARY KEY (ID_SERVICO),
    CONSTRAINT CK_SERVICOS_TIPO   CHECK (TIPO IN ('CONSERTO', 'REVISAO')),
    CONSTRAINT CK_SERVICOS_VALOR  CHECK (VALOR >= 0)
);

-- PECA_CONSERTO: catálogo de peças
CREATE TABLE PECA_CONSERTO (
    ID_PECA    INT IDENTITY(1,1) NOT NULL,
    DESCRICAO  VARCHAR(150)      NOT NULL,
    MODELO     VARCHAR(50)       NOT NULL,   -- veículo/linha a que a peça serve
    VALOR      DECIMAL(10,2)     NOT NULL,   -- preço de tabela atual

    CONSTRAINT PK_PECA_CONSERTO  PRIMARY KEY (ID_PECA),
    CONSTRAINT CK_PECA_VALOR     CHECK (VALOR >= 0)
);
GO


/* =====================================================================
   ENTIDADES DEPENDENTES E ASSOCIATIVAS
   ===================================================================== */

-- VEICULOS: um cliente pode ter vários veículos (1:N)
CREATE TABLE VEICULOS (
    ID_VEICULO  INT IDENTITY(1,1) NOT NULL,
    ID_CLIENTE  INT               NOT NULL,
    PLACA       CHAR(7)           NOT NULL,
    MODELO      VARCHAR(50)       NOT NULL,
    COR         VARCHAR(20)       NULL,
    ANO         SMALLINT          NULL,
    DEFEITO     VARCHAR(200)      NULL,       -- queixa relatada na chegada

    CONSTRAINT PK_VEICULOS          PRIMARY KEY (ID_VEICULO),
    CONSTRAINT FK_VEICULOS_CLIENTE  FOREIGN KEY (ID_CLIENTE)
                                    REFERENCES CLIENTE (ID_CLIENTE),
    CONSTRAINT UQ_VEICULOS_PLACA    UNIQUE (PLACA)
);

-- EQUIPE_MECANICO: N:N — um mecânico pode estar em mais de uma equipe
CREATE TABLE EQUIPE_MECANICO (
    ID_EQUIPE_MEC  INT IDENTITY(1,1) NOT NULL,
    ID_MECANICO    INT               NOT NULL,
    ID_EQUIPE      INT               NOT NULL,

    CONSTRAINT PK_EQUIPE_MECANICO  PRIMARY KEY (ID_EQUIPE_MEC),
    CONSTRAINT FK_EM_MECANICO      FOREIGN KEY (ID_MECANICO)
                                   REFERENCES MECANICO (ID_MECANICO),
    CONSTRAINT FK_EM_EQUIPE        FOREIGN KEY (ID_EQUIPE)
                                   REFERENCES EQUIPE (ID_EQUIPE),
    CONSTRAINT UQ_EM_PAR           UNIQUE (ID_MECANICO, ID_EQUIPE)
);

-- ORDEM_SERVICO: a OS em si. O valor total NÃO é armazenado: é
-- derivado de SERVICOS_APLICADOS + ORDEM_PECAS.
CREATE TABLE ORDEM_SERVICO (
    OS_ID         INT IDENTITY(1,1) NOT NULL,
    ID_VEICULO    INT               NOT NULL,
    ID_EQUIPE     INT               NOT NULL,
    DT_EMISSAO    DATE              NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    DT_PREVISTA   DATE              NULL,     -- prazo combinado com o cliente
    DT_CONCLUSAO  DATE              NULL,     -- quando realmente terminou
    STATUS        VARCHAR(25)       NOT NULL DEFAULT 'AGUARDANDO_AUTORIZACAO',

    CONSTRAINT PK_ORDEM_SERVICO    PRIMARY KEY (OS_ID),
    CONSTRAINT FK_OS_VEICULO       FOREIGN KEY (ID_VEICULO)
                                   REFERENCES VEICULOS (ID_VEICULO),
    CONSTRAINT FK_OS_EQUIPE        FOREIGN KEY (ID_EQUIPE)
                                   REFERENCES EQUIPE (ID_EQUIPE),
    CONSTRAINT CK_OS_STATUS        CHECK (STATUS IN ('AGUARDANDO_AUTORIZACAO',
                                                     'AUTORIZADA',
                                                     'EM_EXECUCAO',
                                                     'CONCLUIDA',
                                                     'CANCELADA')),
    -- só OS concluída tem data de conclusão, e toda OS concluída tem uma
    CONSTRAINT CK_OS_CONCLUSAO     CHECK (
           (STATUS =  'CONCLUIDA' AND DT_CONCLUSAO IS NOT NULL)
        OR (STATUS <> 'CONCLUIDA' AND DT_CONCLUSAO IS NULL)
    ),
    CONSTRAINT CK_OS_DATAS         CHECK (DT_CONCLUSAO >= DT_EMISSAO
                                      AND DT_PREVISTA  >= DT_EMISSAO)
);

-- SERVICOS_APLICADOS: N:N OS x serviço, com o valor cobrado nesta OS
CREATE TABLE SERVICOS_APLICADOS (
    ID_SERV_APLIC  INT IDENTITY(1,1) NOT NULL,
    ID_SERVICO     INT               NOT NULL,
    OS_ID          INT               NOT NULL,
    VALOR_COBRADO  DECIMAL(10,2)     NOT NULL,

    CONSTRAINT PK_SERVICOS_APLICADOS  PRIMARY KEY (ID_SERV_APLIC),
    CONSTRAINT FK_SA_SERVICO          FOREIGN KEY (ID_SERVICO)
                                      REFERENCES SERVICOS (ID_SERVICO),
    CONSTRAINT FK_SA_OS               FOREIGN KEY (OS_ID)
                                      REFERENCES ORDEM_SERVICO (OS_ID),
    CONSTRAINT UQ_SA_PAR              UNIQUE (OS_ID, ID_SERVICO),
    CONSTRAINT CK_SA_VALOR            CHECK (VALOR_COBRADO >= 0)
);

-- ORDEM_PECAS: N:N OS x peça, com quantidade e preço unitário da OS
CREATE TABLE ORDEM_PECAS (
    UniqueID        INT IDENTITY(1,1) NOT NULL,
    ID_PECA         INT               NOT NULL,
    OS_ID           INT               NOT NULL,
    QTDE            INT               NOT NULL DEFAULT 1,
    VALOR_UNITARIO  DECIMAL(10,2)     NOT NULL,

    CONSTRAINT PK_ORDEM_PECAS  PRIMARY KEY (UniqueID),
    CONSTRAINT FK_OP_PECA      FOREIGN KEY (ID_PECA)
                               REFERENCES PECA_CONSERTO (ID_PECA),
    CONSTRAINT FK_OP_OS        FOREIGN KEY (OS_ID)
                               REFERENCES ORDEM_SERVICO (OS_ID),
    CONSTRAINT UQ_OP_PAR       UNIQUE (OS_ID, ID_PECA),
    CONSTRAINT CK_OP_QTDE      CHECK (QTDE > 0),
    CONSTRAINT CK_OP_VALOR     CHECK (VALOR_UNITARIO >= 0)
);
GO


/* =====================================================================
   VIEW — valor de cada OS (atributo derivado)
   ---------------------------------------------------------------------
   Mão de obra e peças são somadas SEPARADAMENTE (uma subconsulta para
   cada) e só depois juntadas à OS. Se as duas tabelas fossem ligadas
   à OS num JOIN só, cada serviço seria repetido para cada peça e a
   soma sairia multiplicada. A query Q05 mostra esse cálculo por extenso.
   ===================================================================== */
CREATE OR ALTER VIEW VW_VALOR_OS AS
SELECT OS.OS_ID,
       OS.STATUS,
       ISNULL(S.MAO_DE_OBRA, 0)                         AS MAO_DE_OBRA,
       ISNULL(P.PECAS, 0)                               AS PECAS,
       ISNULL(S.MAO_DE_OBRA, 0) + ISNULL(P.PECAS, 0)    AS VALOR_TOTAL
FROM   ORDEM_SERVICO OS
LEFT   JOIN (SELECT OS_ID, SUM(VALOR_COBRADO) AS MAO_DE_OBRA
             FROM   SERVICOS_APLICADOS
             GROUP  BY OS_ID) S ON S.OS_ID = OS.OS_ID
LEFT   JOIN (SELECT OS_ID, SUM(QTDE * VALOR_UNITARIO) AS PECAS
             FROM   ORDEM_PECAS
             GROUP  BY OS_ID) P ON P.OS_ID = OS.OS_ID;
GO
