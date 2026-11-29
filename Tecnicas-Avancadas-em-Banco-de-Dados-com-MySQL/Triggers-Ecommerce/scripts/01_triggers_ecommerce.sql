/* =====================================================================
   E-COMMERCE — TRIGGERS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)

   Usa o banco "ecommerce" da Parte 2 (procedures). Se ele não existir,
   é criado aqui. As tabelas usam IF NOT EXISTS e os dados só entram se
   a tabela estiver vazia, então o script pode ser rodado de novo.

   Triggers criadas:
     REMOÇÃO
       trg_cliente_before_delete       guarda o cliente em CLIENTE_EXCLUIDO
                                       antes de apagar a conta
     ATUALIZAÇÃO
       trg_colaborador_before_update   valida a mudança de salário base e
                                       registra em HISTORICO_SALARIO
     INSERÇÃO (complemento do item "novos colaboradores")
       trg_colaborador_before_insert   valida e completa os dados de um
                                       novo colaborador

   Dentro de uma trigger:
     OLD = a linha como estava antes   (existe no UPDATE e no DELETE)
     NEW = a linha como vai ficar      (existe no INSERT e no UPDATE)
   Num BEFORE, dá para alterar NEW antes da gravação, ou cancelar a
   operação com SIGNAL.
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS ecommerce DEFAULT CHARACTER SET utf8mb4;
USE ecommerce;


/* =====================================================================
   TABELAS
   ===================================================================== */

-- CLIENTE: mesma regra do projeto em SQL Server (PF tem CPF, PJ tem CNPJ).
-- No MySQL, UNIQUE já aceita vários NULL, então não precisa de índice filtrado.
CREATE TABLE IF NOT EXISTS CLIENTE (
    ID_CLIENTE    INT AUTO_INCREMENT PRIMARY KEY,
    NOME          VARCHAR(150) NOT NULL,
    TIPO_CLIENTE  CHAR(2)      NOT NULL,
    CPF           CHAR(11)     NULL UNIQUE,
    CNPJ          CHAR(14)     NULL UNIQUE,
    EMAIL         VARCHAR(100) NOT NULL UNIQUE,
    ENDERECO      VARCHAR(200) NOT NULL,
    DATA_CADASTRO DATE         NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT CK_CLIENTE_DOC CHECK (
           (TIPO_CLIENTE = 'PF' AND CPF  IS NOT NULL AND CNPJ IS NULL)
        OR (TIPO_CLIENTE = 'PJ' AND CNPJ IS NOT NULL AND CPF  IS NULL)
    )
);

-- CLIENTE_EXCLUIDO: cópia das contas apagadas. Não tem FK para CLIENTE,
-- porque o cliente original deixa de existir.
CREATE TABLE IF NOT EXISTS CLIENTE_EXCLUIDO (
    ID_EXCLUSAO    INT AUTO_INCREMENT PRIMARY KEY,
    ID_CLIENTE     INT          NOT NULL,
    NOME           VARCHAR(150) NOT NULL,
    TIPO_CLIENTE   CHAR(2)      NOT NULL,
    CPF            CHAR(11),
    CNPJ           CHAR(14),
    EMAIL          VARCHAR(100) NOT NULL,
    ENDERECO       VARCHAR(200) NOT NULL,
    DATA_CADASTRO  DATE         NOT NULL,
    DATA_EXCLUSAO  DATETIME     NOT NULL,
    MOTIVO         VARCHAR(200) NOT NULL,
    EXCLUIDO_POR   VARCHAR(100) NOT NULL
);

-- COLABORADOR: funcionários da loja
CREATE TABLE IF NOT EXISTS COLABORADOR (
    ID_COLABORADOR  INT AUTO_INCREMENT PRIMARY KEY,
    NOME            VARCHAR(150)  NOT NULL,
    CPF             CHAR(11)      NOT NULL UNIQUE,
    CARGO           VARCHAR(50)   NOT NULL,
    SALARIO_BASE    DECIMAL(10,2) NOT NULL,
    DATA_ADMISSAO   DATE          NOT NULL
);

-- HISTORICO_SALARIO: cada mudança de salário base vira uma linha aqui
CREATE TABLE IF NOT EXISTS HISTORICO_SALARIO (
    ID_HISTORICO      INT AUTO_INCREMENT PRIMARY KEY,
    ID_COLABORADOR    INT           NOT NULL,
    SALARIO_ANTERIOR  DECIMAL(10,2) NOT NULL,
    SALARIO_NOVO      DECIMAL(10,2) NOT NULL,
    PERCENTUAL        DECIMAL(6,2)  NOT NULL,
    DATA_ALTERACAO    DATETIME      NOT NULL,
    ALTERADO_POR      VARCHAR(100)  NOT NULL,
    CONSTRAINT FK_HIST_COLABORADOR FOREIGN KEY (ID_COLABORADOR)
        REFERENCES COLABORADOR (ID_COLABORADOR)
);


/* =====================================================================
   TRIGGERS
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_cliente_before_delete;
DROP TRIGGER IF EXISTS trg_colaborador_before_insert;
DROP TRIGGER IF EXISTS trg_colaborador_before_update;

DELIMITER $$

/* ---------------------------------------------------------------------
   REMOÇÃO — BEFORE DELETE em CLIENTE
   Antes de a conta ser apagada, a linha inteira (OLD) é copiada para
   CLIENTE_EXCLUIDO, junto com data, hora e o usuário do banco.

   Motivo da exclusão: uma trigger não recebe parâmetros. Para informar
   o motivo, a aplicação define a variável de sessão @motivo_exclusao
   antes do DELETE e a limpa depois (SET @motivo_exclusao = NULL), para
   que o motivo não "vaze" para a próxima exclusão. A trigger não limpa
   sozinha porque, num DELETE de várias linhas, só a primeira ficaria
   com o motivo.

   Se o INSERT no histórico falhar, o DELETE também é cancelado: os
   dois fazem parte da mesma instrução.
   --------------------------------------------------------------------- */
CREATE TRIGGER trg_cliente_before_delete
BEFORE DELETE ON CLIENTE
FOR EACH ROW
BEGIN
    INSERT INTO CLIENTE_EXCLUIDO
        (ID_CLIENTE, NOME, TIPO_CLIENTE, CPF, CNPJ, EMAIL, ENDERECO,
         DATA_CADASTRO, DATA_EXCLUSAO, MOTIVO, EXCLUIDO_POR)
    VALUES
        (OLD.ID_CLIENTE, OLD.NOME, OLD.TIPO_CLIENTE, OLD.CPF, OLD.CNPJ, OLD.EMAIL, OLD.ENDERECO,
         OLD.DATA_CADASTRO, NOW(), COALESCE(@motivo_exclusao, 'Não informado'), CURRENT_USER());
END $$


/* ---------------------------------------------------------------------
   INSERÇÃO — BEFORE INSERT em COLABORADOR
   Prepara o novo colaborador antes da gravação:
     - tira espaços sobrando do nome;
     - sem data de admissão, assume hoje;
     - recusa salário zerado ou negativo.
   (O histórico não é gravado aqui: num BEFORE INSERT o AUTO_INCREMENT
   ainda não gerou o ID do colaborador.)
   --------------------------------------------------------------------- */
CREATE TRIGGER trg_colaborador_before_insert
BEFORE INSERT ON COLABORADOR
FOR EACH ROW
BEGIN
    SET NEW.NOME = TRIM(NEW.NOME);

    IF NEW.DATA_ADMISSAO IS NULL THEN
        SET NEW.DATA_ADMISSAO = CURDATE();
    END IF;

    IF NEW.SALARIO_BASE IS NULL OR NEW.SALARIO_BASE <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Salário base deve ser maior que zero.';
    END IF;
END $$


/* ---------------------------------------------------------------------
   ATUALIZAÇÃO — BEFORE UPDATE em COLABORADOR
   Só age quando o SALARIO_BASE muda. Outras alterações (cargo, nome)
   passam direto.
     - Redução de salário base é recusada (regra da empresa).
     - Aumento acima de 50% de uma vez é recusado, para pegar erro de
       digitação (ex.: 25000 no lugar de 2500).
     - Toda mudança válida é registrada em HISTORICO_SALARIO, com o
       percentual calculado.
   Num UPDATE de várias linhas, a trigger roda uma vez POR LINHA (FOR
   EACH ROW), então cada colaborador ganha seu próprio registro.
   --------------------------------------------------------------------- */
CREATE TRIGGER trg_colaborador_before_update
BEFORE UPDATE ON COLABORADOR
FOR EACH ROW
BEGIN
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
END $$

DELIMITER ;


/* =====================================================================
   DADOS DE TESTE (só entram se as tabelas estiverem vazias)
   ===================================================================== */
INSERT INTO CLIENTE (NOME, TIPO_CLIENTE, CPF, CNPJ, EMAIL, ENDERECO, DATA_CADASTRO)
SELECT * FROM (
    SELECT 'Ana Souza' AS N, 'PF' AS T, '12345678901' AS CPF, NULL AS CNPJ, 'ana.souza@email.com' AS E,
           'Rua das Flores, 120 - Blumenau/SC' AS ENDE, DATE '2025-03-10' AS DC UNION ALL
    SELECT 'Bruno Lima', 'PF', '98765432100', NULL, 'bruno.lima@email.com',
           'Av. Brasil, 455 - Curitiba/PR', DATE '2025-06-22' UNION ALL
    SELECT 'Loja Exemplo LTDA', 'PJ', NULL, '33444555000122', 'compras@lojaexemplo.com',
           'Rua XV de Novembro, 900 - Joinville/SC', DATE '2025-08-01' UNION ALL
    SELECT 'Carla Mendes', 'PF', '45678912300', NULL, 'carla.mendes@email.com',
           'Rua Sete de Setembro, 33 - Blumenau/SC', DATE '2026-01-15'
) AS T
WHERE NOT EXISTS (SELECT 1 FROM CLIENTE);

-- Sem DATA_ADMISSAO no último: a trigger de inserção preenche com hoje
INSERT INTO COLABORADOR (NOME, CPF, CARGO, SALARIO_BASE, DATA_ADMISSAO)
SELECT * FROM (
    SELECT 'Mariana Alves' AS N, '11111111111' AS CPF, 'Atendente'   AS C, 2400.00 AS S, DATE '2024-02-01' AS D UNION ALL
    SELECT 'Rafael Costa',       '22222222222',        'Atendente',        2400.00,      DATE '2025-05-12'      UNION ALL
    SELECT 'Patrícia Gomes',     '33333333333',        'Estoquista',       2600.00,      DATE '2023-09-18'      UNION ALL
    SELECT '  Vinícius Rocha  ', '44444444444',        'Analista de TI',   5200.00,      NULL
) AS T
WHERE NOT EXISTS (SELECT 1 FROM COLABORADOR);


/* =====================================================================
   TESTES
   ===================================================================== */

-- INSERÇÃO: nome sem espaços e data de admissão preenchida pela trigger
SELECT ID_COLABORADOR, CONCAT('[', NOME, ']') AS NOME, CARGO, SALARIO_BASE, DATA_ADMISSAO
FROM   COLABORADOR;

-- REMOÇÃO: a Carla pede para excluir a conta
SET @motivo_exclusao = 'Solicitação do cliente pelo app';
DELETE FROM CLIENTE WHERE EMAIL = 'carla.mendes@email.com';
SET @motivo_exclusao = NULL;

-- Bruno é excluído sem informar motivo
DELETE FROM CLIENTE WHERE EMAIL = 'bruno.lima@email.com';

SELECT ID_CLIENTE, NOME FROM CLIENTE;                                    -- sobram Ana e Loja Exemplo
SELECT ID_CLIENTE, NOME, EMAIL, DATA_EXCLUSAO, MOTIVO, EXCLUIDO_POR
FROM   CLIENTE_EXCLUIDO;                                                 -- Carla e Bruno guardados

-- ATUALIZAÇÃO: reajuste de 5% para todos os atendentes (uma linha de histórico por pessoa)
UPDATE COLABORADOR SET SALARIO_BASE = ROUND(SALARIO_BASE * 1.05, 2) WHERE CARGO = 'Atendente';

-- ATUALIZAÇÃO: promoção da Patrícia, com mudança de cargo e salário
UPDATE COLABORADOR SET CARGO = 'Supervisora de Estoque', SALARIO_BASE = 3200.00
WHERE  CPF = '33333333333';

-- ATUALIZAÇÃO sem mudar salário: não gera histórico
UPDATE COLABORADOR SET CARGO = 'Analista de TI Pleno' WHERE CPF = '44444444444';

SELECT C.NOME, H.SALARIO_ANTERIOR, H.SALARIO_NOVO, H.PERCENTUAL, H.DATA_ALTERACAO, H.ALTERADO_POR
FROM   HISTORICO_SALARIO H
JOIN   COLABORADOR C ON C.ID_COLABORADOR = H.ID_COLABORADOR
ORDER  BY H.ID_HISTORICO;


/* ---------------------------------------------------------------------
   COMANDOS QUE DEVEM DAR ERRO (descomente um por vez)
   --------------------------------------------------------------------- */
-- UPDATE COLABORADOR SET SALARIO_BASE = 1000.00  WHERE CPF = '11111111111';   -- redução
-- UPDATE COLABORADOR SET SALARIO_BASE = 25200.00 WHERE CPF = '11111111111';   -- aumento > 50%
-- INSERT INTO COLABORADOR (NOME, CPF, CARGO, SALARIO_BASE) VALUES ('Teste', '55555555555', 'Atendente', 0);  -- salário zerado
