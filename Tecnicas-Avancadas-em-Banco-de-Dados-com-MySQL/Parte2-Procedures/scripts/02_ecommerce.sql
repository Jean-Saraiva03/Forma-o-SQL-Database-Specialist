/* =====================================================================
   E-COMMERCE — PROCEDURE DE MANIPULAÇÃO DE DADOS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)

   O projeto de e-commerce deste repositório foi feito em SQL Server.
   Aqui, as tabelas PRODUTO e ESTOQUE foram trazidas para MySQL, com os
   mesmos dados, para servir de base à procedure. As tabelas usam
   CREATE TABLE IF NOT EXISTS: se o banco já existir, nada é apagado.

   Variável de controle (p_acao):
     1 = SELECT  (um produto pelo id, ou todos se p_id for NULL,
                  já com o estoque total somado)
     2 = INSERT
     3 = UPDATE  (só altera os campos enviados; NULL mantém o atual)
     4 = DELETE  (só se o produto não tiver unidades em estoque)
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS ecommerce DEFAULT CHARACTER SET utf8mb4;
USE ecommerce;   -- selecionar o banco ANTES de criar a procedure


/* ---------------------------------------------------------------------
   ESQUEMA (recorte do projeto de e-commerce)
   --------------------------------------------------------------------- */
CREATE TABLE IF NOT EXISTS PRODUTO (
    ID_PRODUTO  INT AUTO_INCREMENT PRIMARY KEY,
    DESCRICAO   VARCHAR(150)  NOT NULL,
    CATEGORIA   VARCHAR(50)   NOT NULL,
    VALOR       DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_PRODUTO_VALOR CHECK (VALOR >= 0)
);

CREATE TABLE IF NOT EXISTS ESTOQUE (
    ID_ESTOQUE    INT AUTO_INCREMENT PRIMARY KEY,
    LOCAL         VARCHAR(100) NOT NULL,
    ID_PRODUTO    INT          NOT NULL,
    QTDE_ESTOQUE  INT          NOT NULL DEFAULT 0,
    CONSTRAINT FK_ESTOQUE_PRODUTO    FOREIGN KEY (ID_PRODUTO) REFERENCES PRODUTO (ID_PRODUTO),
    CONSTRAINT CK_ESTOQUE_QTDE       CHECK (QTDE_ESTOQUE >= 0),
    CONSTRAINT UQ_ESTOQUE_LOCAL_PROD UNIQUE (LOCAL, ID_PRODUTO)
);

-- Dados iguais aos do projeto em SQL Server (só insere se estiver vazio)
INSERT INTO PRODUTO (DESCRICAO, CATEGORIA, VALOR)
SELECT * FROM (
    SELECT 'Camiseta Básica Algodão' AS D, 'Vestuário' AS C,  49.90 AS V UNION ALL
    SELECT 'Calça Jeans Slim',          'Vestuário',    159.90 UNION ALL
    SELECT 'Tênis Esportivo',           'Calçados',     299.00 UNION ALL
    SELECT 'Fone de Ouvido Bluetooth',  'Eletrônicos',  189.90 UNION ALL
    SELECT 'Mouse Sem Fio',             'Eletrônicos',   79.90 UNION ALL
    SELECT 'Garrafa Térmica 1L',        'Casa',          89.00 UNION ALL
    SELECT 'Luminária de Mesa LED',     'Casa',         129.90
) AS T
WHERE NOT EXISTS (SELECT 1 FROM PRODUTO);

INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE)
SELECT * FROM (
    SELECT 'CD Blumenau' AS L, 1 AS P, 120 AS Q UNION ALL
    SELECT 'CD Blumenau', 2,  40 UNION ALL
    SELECT 'CD Curitiba', 2,  15 UNION ALL
    SELECT 'CD Blumenau', 3,   8 UNION ALL
    SELECT 'CD Curitiba', 4,   0 UNION ALL
    SELECT 'CD Blumenau', 4,  25 UNION ALL
    SELECT 'CD Blumenau', 5,  60 UNION ALL
    SELECT 'CD Curitiba', 6,   5 UNION ALL
    SELECT 'CD Curitiba', 7,  30
) AS T
WHERE NOT EXISTS (SELECT 1 FROM ESTOQUE);


/* =====================================================================
   PROCEDURE sp_produto
   ---------------------------------------------------------------------
   Parâmetros:
     p_acao        variável de controle (1 a 4, veja o cabeçalho)
     p_id_produto  produto alvo (SELECT/UPDATE/DELETE)
     p_descricao, p_categoria, p_valor   dados do produto

   Estrutura: IF / ELSEIF escolhe a ação (o script da universidade usa
   CASE; aqui fica o outro formato, para mostrar os dois). Dentro de
   cada ramo, IFs validam as regras de negócio.

   Regra no DELETE: produto com unidades em estoque não pode ser
   apagado. Se o estoque estiver zerado, as linhas de ESTOQUE são
   removidas junto, dentro de uma TRANSAÇÃO: ou sai tudo, ou nada.
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_produto;

DELIMITER $$

CREATE PROCEDURE sp_produto (
    IN p_acao        TINYINT,
    IN p_id_produto  INT,
    IN p_descricao   VARCHAR(150),
    IN p_categoria   VARCHAR(50),
    IN p_valor       DECIMAL(10,2)
)
BEGIN
    DECLARE v_estoque INT DEFAULT 0;

    -- Se qualquer comando falhar no meio da transação, desfaz e repassa o erro
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Ações 3 e 4 precisam de um produto que exista
    IF p_acao IN (3, 4)
       AND NOT EXISTS (SELECT 1 FROM PRODUTO WHERE ID_PRODUTO = p_id_produto) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Produto não encontrado.';
    END IF;

    -- Valor negativo nunca é aceito (insert ou update)
    IF p_valor < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O valor do produto não pode ser negativo.';
    END IF;

    -- 1: SELECT -----------------------------------------------------------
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

    -- 2: INSERT -----------------------------------------------------------
    ELSEIF p_acao = 2 THEN
        IF p_descricao IS NULL OR p_categoria IS NULL OR p_valor IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Para inserir, informe descrição, categoria e valor.';
        END IF;

        INSERT INTO PRODUTO (DESCRICAO, CATEGORIA, VALOR)
        VALUES (p_descricao, p_categoria, p_valor);

        SELECT LAST_INSERT_ID() AS ID_PRODUTO_CRIADO,
               'Produto inserido.' AS MENSAGEM;

    -- 3: UPDATE -----------------------------------------------------------
    ELSEIF p_acao = 3 THEN
        UPDATE PRODUTO
        SET    DESCRICAO = COALESCE(p_descricao, DESCRICAO),
               CATEGORIA = COALESCE(p_categoria, CATEGORIA),
               VALOR     = COALESCE(p_valor,     VALOR)
        WHERE  ID_PRODUTO = p_id_produto;

        SELECT p_id_produto AS ID_PRODUTO, 'Produto atualizado.' AS MENSAGEM;

    -- 4: DELETE -----------------------------------------------------------
    ELSEIF p_acao = 4 THEN
        SELECT COALESCE(SUM(QTDE_ESTOQUE), 0) INTO v_estoque
        FROM   ESTOQUE
        WHERE  ID_PRODUTO = p_id_produto;

        IF v_estoque > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Produto ainda tem unidades em estoque e não pode ser removido.';
        END IF;

        START TRANSACTION;
            DELETE FROM ESTOQUE WHERE ID_PRODUTO = p_id_produto;   -- linhas zeradas
            DELETE FROM PRODUTO WHERE ID_PRODUTO = p_id_produto;
        COMMIT;

        SELECT p_id_produto AS ID_PRODUTO, 'Produto removido.' AS MENSAGEM;

    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ação inválida. Use 1 (select), 2 (insert), 3 (update) ou 4 (delete).';
    END IF;
END $$

DELIMITER ;


/* =====================================================================
   CHAMADAS
   ===================================================================== */

-- 1. Consultar todos os produtos, com o estoque total
CALL sp_produto(1, NULL, NULL, NULL, NULL);

-- 2. Inserir um produto novo (ainda sem estoque)
CALL sp_produto(2, NULL, 'Mochila Executiva', 'Acessórios', 219.90);

-- 3. Reajustar só o preço do Mouse Sem Fio (id 5)
CALL sp_produto(3, 5, NULL, NULL, 84.90);

-- 1. Conferir o produto alterado
CALL sp_produto(1, 5, NULL, NULL, NULL);

-- 4. Remover a mochila, que não tem estoque (id gerado no insert acima)
SET @id_mochila = (SELECT ID_PRODUTO FROM PRODUTO WHERE DESCRICAO = 'Mochila Executiva');
CALL sp_produto(4, @id_mochila, NULL, NULL, NULL);

-- Resultado final
CALL sp_produto(1, NULL, NULL, NULL, NULL);


/* ---------------------------------------------------------------------
   CHAMADAS QUE DEVEM DAR ERRO (descomente uma por vez)
   --------------------------------------------------------------------- */
-- CALL sp_produto(4, 7, NULL, NULL, NULL);                 -- Luminária tem 30 unidades em estoque
-- CALL sp_produto(3, 999, NULL, NULL, 10.00);              -- produto não existe
-- CALL sp_produto(3, 1, NULL, NULL, -5.00);                -- valor negativo
-- CALL sp_produto(2, NULL, 'Sem categoria', NULL, 10.00);  -- faltam dados
-- CALL sp_produto(0, NULL, NULL, NULL, NULL);              -- ação inválida
