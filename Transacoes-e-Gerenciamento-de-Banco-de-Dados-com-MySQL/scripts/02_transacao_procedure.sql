/* =====================================================================
   E-COMMERCE — PARTE 2. TRANSAÇÃO DENTRO DE UMA PROCEDURE
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46)
   Rode depois do 00_preparacao.sql.

   sp_registrar_pedido registra uma venda inteira numa transação:
     1. cria o PEDIDO;
        (procura um CD com estoque; se não houver, ROLLBACK total)
     2. cria o ITEM_PEDIDO, com o preço do momento;
     3. dá baixa no ESTOQUE do CD escolhido;
     ---- SAVEPOINT sp_antes_cupom ----
     4. aplica o cupom de desconto (opcional).

   Verificação de erro, com dois níveis de ROLLBACK:

   ROLLBACK TOTAL — erro nos passos 1 a 3 (cliente ou produto
     inexistente, estoque insuficiente, qualquer erro do banco).
     Desfaz TUDO: não fica pedido pela metade nem estoque baixado sem
     venda.

   ROLLBACK PARCIAL (TO SAVEPOINT) — erro no passo 4 (cupom
     inexistente, vencido ou esgotado). Desfaz SÓ o cupom: a venda é
     mantida, sem desconto, e a procedure avisa o motivo. Um cupom
     ruim não deve fazer o cliente perder a compra.
   ===================================================================== */
USE ecommerce;   -- selecionar o banco ANTES de criar a procedure

DROP PROCEDURE IF EXISTS sp_registrar_pedido;

DELIMITER $$

CREATE PROCEDURE sp_registrar_pedido (
    IN p_id_cliente  INT,
    IN p_id_produto  INT,
    IN p_qtde        INT,
    IN p_cupom       VARCHAR(20)    -- NULL = sem cupom
)
BEGIN
    DECLARE v_valor_unit  DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_local       VARCHAR(100)  DEFAULT NULL;
    DECLARE v_id_pedido   INT           DEFAULT NULL;
    DECLARE v_percentual  DECIMAL(5,2)  DEFAULT NULL;
    DECLARE v_validade    DATE          DEFAULT NULL;
    DECLARE v_msg_cupom   VARCHAR(255)  DEFAULT 'Sem cupom';

    /* -----------------------------------------------------------------
       HANDLER DO ROLLBACK TOTAL
       Qualquer erro fora do bloco do cupom cai aqui: desfaz a
       transação inteira e repassa o erro original para quem chamou.
       ----------------------------------------------------------------- */
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_qtde IS NULL OR p_qtde <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade deve ser maior que zero.';
    END IF;

    START TRANSACTION;

        -- Cliente precisa existir
        IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE ID_CLIENTE = p_id_cliente) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente não encontrado.';
        END IF;

        -- Preço atual do produto
        SELECT VALOR INTO v_valor_unit
        FROM   PRODUTO
        WHERE  ID_PRODUTO = p_id_produto;

        IF v_valor_unit IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Produto não encontrado.';
        END IF;

        -- 1. Pedido
        INSERT INTO PEDIDO (ID_CLIENTE, VALOR_PRODUTOS)
        VALUES (p_id_cliente, v_valor_unit * p_qtde);

        SET v_id_pedido = LAST_INSERT_ID();

        /* CD com quantidade suficiente (o de maior saldo).
           FOR UPDATE trava a linha do estoque até o fim da transação:
           duas vendas ao mesmo tempo não conseguem vender a mesma
           unidade. A segunda espera a primeira terminar. */
        SELECT LOCAL INTO v_local
        FROM   ESTOQUE
        WHERE  ID_PRODUTO   = p_id_produto
          AND  QTDE_ESTOQUE >= p_qtde
        ORDER  BY QTDE_ESTOQUE DESC
        LIMIT  1
        FOR UPDATE;

        -- Sem estoque: o PEDIDO acima já foi gravado, e o ROLLBACK total
        -- do handler geral é que o apaga.
        IF v_local IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estoque insuficiente em todos os CDs.';
        END IF;

        -- 2. Item
        INSERT INTO ITEM_PEDIDO (ID_PEDIDO, ID_PRODUTO, LOCAL_SAIDA, QTDE, VALOR_UNITARIO)
        VALUES (v_id_pedido, p_id_produto, v_local, p_qtde, v_valor_unit);

        -- 3. Baixa no estoque
        UPDATE ESTOQUE
        SET    QTDE_ESTOQUE = QTDE_ESTOQUE - p_qtde
        WHERE  ID_PRODUTO = p_id_produto AND LOCAL = v_local;

        -- Daqui para trás a venda está montada. O que vier depois pode
        -- ser desfeito sozinho.
        SAVEPOINT sp_antes_cupom;

        -- 4. Cupom
        IF p_cupom IS NOT NULL THEN
            bloco_cupom: BEGIN
                /* HANDLER DO ROLLBACK PARCIAL
                   Declarado dentro deste bloco, ele tem prioridade
                   sobre o handler geral para erros que acontecem aqui.
                   Volta ao savepoint e guarda o motivo. A transação
                   continua e chega ao COMMIT. */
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

                -- Cupom esgotado: o próprio banco recusa, pela CHECK
                -- CK_CUPOM_USOS (USOS <= LIMITE_USOS). Erro 3819.
                UPDATE CUPOM SET USOS = USOS + 1 WHERE CODIGO = p_cupom;

                UPDATE PEDIDO
                SET    DESCONTO     = ROUND(VALOR_PRODUTOS * v_percentual / 100, 2),
                       CODIGO_CUPOM = p_cupom
                WHERE  ID_PEDIDO = v_id_pedido;

                SET v_msg_cupom = CONCAT('Cupom ', p_cupom, ' aplicado (', v_percentual, '%).');
            END bloco_cupom;
        END IF;

    COMMIT;

    -- Resumo da venda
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
END $$

DELIMITER ;


/* =====================================================================
   CHAMADAS
   Clientes existentes: 1 (Ana Souza) e 3 (Loja Exemplo LTDA).
   ===================================================================== */

-- Fotografia antes dos testes
SELECT ID_PRODUTO, LOCAL, QTDE_ESTOQUE FROM ESTOQUE WHERE ID_PRODUTO IN (1, 3, 5) ORDER BY ID_PRODUTO, LOCAL;
SELECT COUNT(*) AS pedidos_antes FROM PEDIDO;

-- ✅ 1. Venda com cupom válido: 10% de desconto
CALL sp_registrar_pedido(1, 1, 2, 'BEMVINDO10');

-- ✅ 2. Venda sem cupom
CALL sp_registrar_pedido(3, 4, 5, NULL);

-- 🟡 3. ROLLBACK PARCIAL, cupom vencido: venda registrada, sem desconto
CALL sp_registrar_pedido(3, 5, 3, 'BLACKFRIDAY25');

-- 🟡 4. ROLLBACK PARCIAL, cupom esgotado (a CHECK do banco recusa): venda registrada, sem desconto
CALL sp_registrar_pedido(1, 6, 1, 'VIP15');

-- 🟡 5. ROLLBACK PARCIAL, cupom que não existe
CALL sp_registrar_pedido(1, 2, 1, 'CUPOMFALSO');

-- Conferência: 5 pedidos novos. Só o 1º tem desconto, e o BEMVINDO10 tem 1 uso
SELECT ID_PEDIDO, ID_CLIENTE, VALOR_PRODUTOS, DESCONTO, CODIGO_CUPOM FROM PEDIDO ORDER BY ID_PEDIDO;
SELECT CODIGO, USOS, LIMITE_USOS FROM CUPOM;


/* ---------------------------------------------------------------------
   ROLLBACK TOTAL: estas chamadas DEVEM dar erro, e nada pode sobrar.
   Elas ficam comentadas para o script rodar até o fim; descomente
   uma por vez para testar.
   --------------------------------------------------------------------- */
-- ❌ Estoque insuficiente: há só 8 tênis
-- CALL sp_registrar_pedido(1, 3, 50, NULL);

-- ❌ Cliente inexistente
-- CALL sp_registrar_pedido(999, 1, 1, NULL);

-- ❌ Produto inexistente
-- CALL sp_registrar_pedido(1, 999, 1, NULL);

-- Depois de cada erro: nenhum pedido novo e o estoque dos tênis intacto (8).
-- No erro de estoque, o pedido CHEGOU a ser inserido e foi desfeito: o
-- próximo ID_PEDIDO pula um número (o AUTO_INCREMENT não volta no ROLLBACK).
-- SELECT COUNT(*) AS pedidos FROM PEDIDO;
-- SELECT QTDE_ESTOQUE FROM ESTOQUE WHERE ID_PRODUTO = 3;
