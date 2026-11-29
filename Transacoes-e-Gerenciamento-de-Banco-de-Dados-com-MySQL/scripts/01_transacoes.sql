/* =====================================================================
   E-COMMERCE — PARTE 1. TRANSAÇÕES (sem procedure)
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46)
   Rode depois do 00_preparacao.sql.

   Uma transação agrupa vários comandos numa unidade "tudo ou nada":
     COMMIT    confirma tudo de uma vez
     ROLLBACK  desfaz tudo desde o START TRANSACTION
     SAVEPOINT marca um ponto intermediário para desfazer só uma parte

   Enquanto a transação não termina, as alterações só são vistas pela
   própria sessão. Outra conexão continua vendo os dados antigos até o
   COMMIT (isolamento padrão do InnoDB: REPEATABLE READ).

   ⚠️ Comandos DDL (CREATE, ALTER, DROP, TRUNCATE) fazem COMMIT
   implícito: eles confirmam a transação aberta e não podem ser
   desfeitos. Por isso não aparecem dentro das transações abaixo.
   ===================================================================== */
USE ecommerce;


/* ---------------------------------------------------------------------
   DESLIGANDO O AUTOCOMMIT
   Com autocommit = 1 (padrão), cada comando é confirmado sozinho, na
   hora. Com 0, nada é gravado de verdade até um COMMIT.
   Vale só para esta sessão (conexão); as outras não são afetadas.
   --------------------------------------------------------------------- */
SET autocommit = 0;
SELECT @@autocommit AS autocommit;   -- 0


/* =====================================================================
   TRANSAÇÃO 1 — Transferência de estoque entre CDs  (termina em COMMIT)
   ---------------------------------------------------------------------
   Mover 20 camisetas do CD Blumenau para o CD Curitiba são DOIS
   comandos: tirar de um lado e pôr do outro. Se só o primeiro
   rodasse, 20 camisetas "sumiriam". A transação garante os dois ou
   nenhum.
   ===================================================================== */
-- Antes
SELECT LOCAL, QTDE_ESTOQUE FROM ESTOQUE WHERE ID_PRODUTO = 1 ORDER BY LOCAL;

START TRANSACTION;

    UPDATE ESTOQUE
    SET    QTDE_ESTOQUE = QTDE_ESTOQUE - 20
    WHERE  ID_PRODUTO = 1 AND LOCAL = 'CD Blumenau';

    -- Curitiba ainda não tem camisetas: cria a linha, ou soma se já existir
    INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE)
    VALUES ('CD Curitiba', 1, 20)
    ON DUPLICATE KEY UPDATE QTDE_ESTOQUE = QTDE_ESTOQUE + 20;

    -- Conferência dentro da transação: o total continua o mesmo
    SELECT LOCAL, QTDE_ESTOQUE FROM ESTOQUE WHERE ID_PRODUTO = 1 ORDER BY LOCAL;
    SELECT SUM(QTDE_ESTOQUE) AS total_camisetas FROM ESTOQUE WHERE ID_PRODUTO = 1;

COMMIT;


/* =====================================================================
   TRANSAÇÃO 2 — Erro de digitação desfeito  (termina em ROLLBACK)
   ---------------------------------------------------------------------
   A intenção era uma promoção de 50% só em Vestuário, mas o filtro de
   categoria ficou de fora e TODOS os produtos caíram pela metade.
   Como nada foi confirmado, o ROLLBACK volta tudo ao que era.

   (O filtro "ID_PRODUTO > 0" está aí só para o comando passar no
   "Safe Updates" do MySQL Workbench, que bloqueia UPDATE sem a chave
   no WHERE. Na prática, ele atinge a tabela inteira.)
   ===================================================================== */
START TRANSACTION;

    UPDATE PRODUTO SET VALOR = ROUND(VALOR * 0.5, 2) WHERE ID_PRODUTO > 0;   -- faltou: AND CATEGORIA = 'Vestuário'

    -- Conferindo antes de confirmar: os 7 produtos foram afetados!
    SELECT ID_PRODUTO, DESCRICAO, CATEGORIA, VALOR FROM PRODUTO;

ROLLBACK;

-- Depois do ROLLBACK: os preços voltaram ao original
SELECT ID_PRODUTO, DESCRICAO, CATEGORIA, VALOR FROM PRODUTO;


/* =====================================================================
   TRANSAÇÃO 3 — Cadastro com SAVEPOINT  (desfaz só uma parte)
   ---------------------------------------------------------------------
   Cadastro de um produto novo com estoque inicial. Depois do ponto de
   salvamento, um segundo lançamento sai errado (local trocado). O
   ROLLBACK TO SAVEPOINT desfaz só esse lançamento; o produto e o
   estoque correto ficam, e o COMMIT confirma o resto.
   ===================================================================== */
START TRANSACTION;

    INSERT INTO PRODUTO (DESCRICAO, CATEGORIA, VALOR)
    VALUES ('Caderno Universitário 10 Matérias', 'Papelaria', 32.90);

    SET @id_caderno = LAST_INSERT_ID();

    INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE)
    VALUES ('CD Blumenau', @id_caderno, 200);

    SAVEPOINT sp_produto_cadastrado;

    -- Lançamento errado: era para o CD Curitiba
    INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE)
    VALUES ('CD Sao Paulo', @id_caderno, 80);

    ROLLBACK TO SAVEPOINT sp_produto_cadastrado;   -- desfaz só o lançamento errado

    INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE)
    VALUES ('CD Curitiba', @id_caderno, 80);

COMMIT;

-- Resultado: produto cadastrado, com estoque só em Blumenau e Curitiba
SELECT P.DESCRICAO, E.LOCAL, E.QTDE_ESTOQUE
FROM   PRODUTO P
JOIN   ESTOQUE E ON E.ID_PRODUTO = P.ID_PRODUTO
WHERE  P.ID_PRODUTO = @id_caderno
ORDER  BY E.LOCAL;


/* ---------------------------------------------------------------------
   RELIGANDO O AUTOCOMMIT
   --------------------------------------------------------------------- */
SET autocommit = 1;
SELECT @@autocommit AS autocommit;   -- 1
