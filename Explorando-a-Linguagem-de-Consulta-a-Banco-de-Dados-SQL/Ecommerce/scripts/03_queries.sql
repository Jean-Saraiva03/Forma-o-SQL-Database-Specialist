/* =====================================================================
   E-COMMERCE — 03. QUERIES DE TESTE
   ---------------------------------------------------------------------
   Cada query responde a uma PERGUNTA de negócio. A linha "Cláusulas"
   indica quais tópicos exigidos pelo desafio ela cobre:
     SELECT · WHERE · atributo derivado · ORDER BY · HAVING · JOIN
   ===================================================================== */
USE ECOMMERCE;
GO


/* ---------------------------------------------------------------------
   Q01. Quais produtos a loja vende?
   Cláusulas: SELECT simples
   --------------------------------------------------------------------- */
SELECT ID_PRODUTO, DESCRICAO, CATEGORIA, VALOR
FROM   PRODUTO;


/* ---------------------------------------------------------------------
   Q02. Quais clientes são pessoa jurídica, e qual o CNPJ deles?
   Cláusulas: SELECT, WHERE
   --------------------------------------------------------------------- */
SELECT NOME, CNPJ, ENDERECO
FROM   CLIENTE
WHERE  TIPO_CLIENTE = 'PJ';


/* ---------------------------------------------------------------------
   Q03. Quais pedidos foram feitos em novembro de 2026, do mais recente
        para o mais antigo?
   Cláusulas: WHERE (faixa de datas), ORDER BY
   --------------------------------------------------------------------- */
SELECT ID_PEDIDO, DATA_PEDIDO, STATUS_PEDIDO
FROM   PEDIDO
WHERE  DATA_PEDIDO >= '2026-11-01'
  AND  DATA_PEDIDO <  '2026-12-01'
ORDER  BY DATA_PEDIDO DESC;


/* ---------------------------------------------------------------------
   Q04. Em que faixa de preço está cada produto?
   Cláusulas: atributo derivado (CASE), ORDER BY
   --------------------------------------------------------------------- */
SELECT DESCRICAO,
       VALOR,
       CASE
           WHEN VALOR < 80   THEN 'Econômico'
           WHEN VALOR < 200  THEN 'Intermediário'
           ELSE                   'Premium'
       END AS FAIXA_PRECO
FROM   PRODUTO
ORDER  BY VALOR DESC;


/* ---------------------------------------------------------------------
   Q05. Quantos pedidos foram feitos por cada cliente?
        (inclui quem nunca comprou, com zero)
   Cláusulas: LEFT JOIN, COUNT, ORDER BY
   --------------------------------------------------------------------- */
SELECT C.NOME,
       C.TIPO_CLIENTE,
       COUNT(P.ID_PEDIDO) AS QTD_PEDIDOS
FROM   CLIENTE C
LEFT JOIN PEDIDO P ON P.ID_CLIENTE = C.ID_CLIENTE
GROUP  BY C.NOME, C.TIPO_CLIENTE
ORDER  BY QTD_PEDIDOS DESC, C.NOME;


/* ---------------------------------------------------------------------
   Q06. Qual o valor de cada pedido (itens + frete)?
   Cláusulas: JOIN, atributos derivados (SUBTOTAL e TOTAL), ORDER BY
   --------------------------------------------------------------------- */
SELECT P.ID_PEDIDO,
       C.NOME,
       P.STATUS_PEDIDO,
       SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO)                 AS VALOR_ITENS,
       P.VALOR_FRETE,
       SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) + P.VALOR_FRETE AS VALOR_TOTAL
FROM   PEDIDO   P
INNER JOIN CLIENTE  C  ON C.ID_CLIENTE = P.ID_CLIENTE
INNER JOIN CARRINHO CA ON CA.ID_PEDIDO = P.ID_PEDIDO
GROUP  BY P.ID_PEDIDO, C.NOME, P.STATUS_PEDIDO, P.VALOR_FRETE
ORDER  BY VALOR_TOTAL DESC;


/* ---------------------------------------------------------------------
   Q07. Quais clientes já gastaram mais de R$ 500 (sem contar cancelados)?
   Cláusulas: JOIN, WHERE, HAVING, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT C.NOME,
       COUNT(DISTINCT P.ID_PEDIDO)                  AS QTD_PEDIDOS,
       SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO)      AS TOTAL_GASTO
FROM   CLIENTE  C
INNER JOIN PEDIDO   P  ON P.ID_CLIENTE = C.ID_CLIENTE
INNER JOIN CARRINHO CA ON CA.ID_PEDIDO = P.ID_PEDIDO
WHERE  P.STATUS_PEDIDO <> 'CANCELADO'
GROUP  BY C.NOME
HAVING SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) > 500
ORDER  BY TOTAL_GASTO DESC;


/* ---------------------------------------------------------------------
   Q08. Algum vendedor também é fornecedor?
   Cláusulas: JOIN (pelo CNPJ, que identifica a empresa nas duas tabelas)
   --------------------------------------------------------------------- */
SELECT V.RAZAO_SOCIAL AS VENDEDOR,
       F.RAZAO_SOCIAL AS FORNECEDOR,
       V.CNPJ
FROM   VENDEDOR   V
INNER JOIN FORNECEDOR F ON F.CNPJ = V.CNPJ;


/* ---------------------------------------------------------------------
   Q09. Relação de nomes dos fornecedores e nomes dos produtos
   Cláusulas: JOIN (através da tabela associativa N:N), ORDER BY
   --------------------------------------------------------------------- */
SELECT F.RAZAO_SOCIAL AS FORNECEDOR,
       PR.DESCRICAO   AS PRODUTO
FROM   PRODUTO_FORNECEDOR PF
INNER JOIN FORNECEDOR F  ON F.ID_FORNECEDOR = PF.ID_FORNECEDOR
INNER JOIN PRODUTO    PR ON PR.ID_PRODUTO   = PF.ID_PRODUTO
ORDER  BY F.RAZAO_SOCIAL, PR.DESCRICAO;


/* ---------------------------------------------------------------------
   Q10. Relação de produtos, fornecedores e estoques
        (quem fornece, onde está guardado e quanto tem)
   Cláusulas: JOIN de 4 tabelas, ORDER BY
   --------------------------------------------------------------------- */
SELECT PR.DESCRICAO    AS PRODUTO,
       F.RAZAO_SOCIAL  AS FORNECEDOR,
       E.LOCAL,
       E.QTDE_ESTOQUE
FROM   PRODUTO PR
INNER JOIN PRODUTO_FORNECEDOR PF ON PF.ID_PRODUTO   = PR.ID_PRODUTO
INNER JOIN FORNECEDOR         F  ON F.ID_FORNECEDOR = PF.ID_FORNECEDOR
INNER JOIN ESTOQUE            E  ON E.ID_PRODUTO    = PR.ID_PRODUTO
ORDER  BY PR.DESCRICAO, E.LOCAL;


/* ---------------------------------------------------------------------
   Q11. Quais produtos têm mais de um fornecedor?
   Cláusulas: JOIN, HAVING
   --------------------------------------------------------------------- */
SELECT PR.DESCRICAO,
       COUNT(*) AS QTD_FORNECEDORES
FROM   PRODUTO_FORNECEDOR PF
INNER JOIN PRODUTO PR ON PR.ID_PRODUTO = PF.ID_PRODUTO
GROUP  BY PR.DESCRICAO
HAVING COUNT(*) > 1;


/* ---------------------------------------------------------------------
   Q12. Qual o status e o código de rastreio de cada entrega, e quantos
        dias levou (ou está levando) desde o envio?
   Cláusulas: JOIN, atributo derivado (DATEDIFF + CASE), ORDER BY
   --------------------------------------------------------------------- */
SELECT P.ID_PEDIDO,
       C.NOME,
       EN.STATUS_ENTREGA,
       COALESCE(EN.CODIGO_RASTREIO, '(ainda sem código)') AS RASTREIO,
       EN.DATA_ENVIO,
       EN.DATA_ENTREGA,
       CASE
           WHEN EN.DATA_ENVIO IS NULL THEN NULL
           ELSE DATEDIFF(DAY, EN.DATA_ENVIO, COALESCE(EN.DATA_ENTREGA, CAST('2026-11-29' AS DATE)))
       END AS DIAS_DESDE_ENVIO
FROM   ENTREGA EN
INNER JOIN PEDIDO  P ON P.ID_PEDIDO  = EN.ID_PEDIDO
INNER JOIN CLIENTE C ON C.ID_CLIENTE = P.ID_CLIENTE
ORDER  BY P.ID_PEDIDO;
-- Em produção, troque a data fixa '2026-11-29' por CAST(GETDATE() AS DATE).
-- A data fixa existe só para o resultado bater com o README.


/* ---------------------------------------------------------------------
   Q13. Qual o prazo médio de entrega (em dias) dos pedidos já entregues?
   Cláusulas: WHERE, atributo derivado (AVG de DATEDIFF)
   --------------------------------------------------------------------- */
SELECT AVG(CAST(DATEDIFF(DAY, DATA_ENVIO, DATA_ENTREGA) AS DECIMAL(5,1))) AS PRAZO_MEDIO_DIAS
FROM   ENTREGA
WHERE  STATUS_ENTREGA = 'ENTREGUE';


/* ---------------------------------------------------------------------
   Q14. Quais pedidos já foram pagos mas ainda não saíram para entrega?
   Cláusulas: JOIN, WHERE
   --------------------------------------------------------------------- */
SELECT P.ID_PEDIDO, C.NOME, P.DATA_PEDIDO, EN.STATUS_ENTREGA
FROM   PEDIDO P
INNER JOIN CLIENTE C  ON C.ID_CLIENTE = P.ID_CLIENTE
INNER JOIN ENTREGA EN ON EN.ID_PEDIDO = P.ID_PEDIDO
WHERE  P.STATUS_PEDIDO  = 'PAGO'
  AND  EN.STATUS_ENTREGA = 'AGUARDANDO_ENVIO';


/* ---------------------------------------------------------------------
   Q15. Quais clientes têm mais de uma forma de pagamento cadastrada,
        e quais são?
   Cláusulas: JOIN, HAVING, STRING_AGG (SQL Server 2017+)
   --------------------------------------------------------------------- */
SELECT C.NOME,
       COUNT(*)                         AS QTD_FORMAS,
       STRING_AGG(MP.TIPO_PAG, ', ')    AS FORMAS
FROM   CLIENTE_PAG CP
INNER JOIN CLIENTE          C  ON C.ID_CLIENTE = CP.ID_CLIENTE
INNER JOIN METODO_PAGAMENTO MP ON MP.PAG_ID    = CP.PAG_ID
GROUP  BY C.NOME
HAVING COUNT(*) > 1
ORDER  BY QTD_FORMAS DESC;


/* ---------------------------------------------------------------------
   Q16. Qual forma de pagamento é mais usada nos pedidos (sem cancelados)?
   Cláusulas: JOIN, WHERE, ORDER BY
   --------------------------------------------------------------------- */
SELECT MP.TIPO_PAG,
       COUNT(*) AS QTD_PEDIDOS
FROM   PEDIDO P
INNER JOIN METODO_PAGAMENTO MP ON MP.PAG_ID = P.PAG_ID
WHERE  P.STATUS_PEDIDO <> 'CANCELADO'
GROUP  BY MP.TIPO_PAG
ORDER  BY QTD_PEDIDOS DESC;


/* ---------------------------------------------------------------------
   Q17. Qual o faturamento por categoria? Mostrar só as que passaram
        de R$ 1.000.
   Cláusulas: JOIN, WHERE, HAVING, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT PR.CATEGORIA,
       SUM(CA.QTD_PRODUTO)                     AS ITENS_VENDIDOS,
       SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) AS FATURAMENTO
FROM   CARRINHO CA
INNER JOIN PRODUTO PR ON PR.ID_PRODUTO = CA.ID_PRODUTO
INNER JOIN PEDIDO  P  ON P.ID_PEDIDO   = CA.ID_PEDIDO
WHERE  P.STATUS_PEDIDO <> 'CANCELADO'
GROUP  BY PR.CATEGORIA
HAVING SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) > 1000
ORDER  BY FATURAMENTO DESC;


/* ---------------------------------------------------------------------
   Q18. Qual o ticket médio de pedido de clientes PF e de clientes PJ?
   Cláusulas: JOIN, WHERE, atributo derivado (AVG sobre subconsulta)
   --------------------------------------------------------------------- */
SELECT T.TIPO_CLIENTE,
       COUNT(*)                                  AS QTD_PEDIDOS,
       CAST(AVG(T.VALOR_PEDIDO) AS DECIMAL(10,2)) AS TICKET_MEDIO
FROM (
    SELECT C.TIPO_CLIENTE,
           P.ID_PEDIDO,
           SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) AS VALOR_PEDIDO
    FROM   PEDIDO   P
    INNER JOIN CLIENTE  C  ON C.ID_CLIENTE = P.ID_CLIENTE
    INNER JOIN CARRINHO CA ON CA.ID_PEDIDO = P.ID_PEDIDO
    WHERE  P.STATUS_PEDIDO <> 'CANCELADO'
    GROUP  BY C.TIPO_CLIENTE, P.ID_PEDIDO
) AS T
GROUP  BY T.TIPO_CLIENTE;


/* ---------------------------------------------------------------------
   Q19. Quais produtos estão com estoque baixo (até 10 unidades) em
        algum local?
   Cláusulas: JOIN, WHERE, ORDER BY
   --------------------------------------------------------------------- */
SELECT E.LOCAL, PR.DESCRICAO, E.QTDE_ESTOQUE
FROM   ESTOQUE E
INNER JOIN PRODUTO PR ON PR.ID_PRODUTO = E.ID_PRODUTO
WHERE  E.QTDE_ESTOQUE <= 10
ORDER  BY E.QTDE_ESTOQUE;


/* ---------------------------------------------------------------------
   Q20. Quais produtos nunca foram vendidos?
   Cláusulas: LEFT JOIN + IS NULL
   --------------------------------------------------------------------- */
SELECT PR.DESCRICAO, PR.CATEGORIA
FROM   PRODUTO PR
LEFT JOIN CARRINHO CA ON CA.ID_PRODUTO = PR.ID_PRODUTO
WHERE  CA.ID_CARRINHO IS NULL;


/* ---------------------------------------------------------------------
   Q21. Quanto cada vendedor terceiro tem em mercadoria disponível?
   Cláusulas: JOIN, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT V.RAZAO_SOCIAL                       AS VENDEDOR,
       CASE WHEN V.CNPJ IS NOT NULL THEN 'PJ' ELSE 'PF' END AS TIPO,
       SUM(PV.QTD_PRODUTO)                  AS UNIDADES,
       SUM(PV.QTD_PRODUTO * PR.VALOR)       AS VALOR_EM_MERCADORIA
FROM   VENDEDOR V
INNER JOIN PRODUTO_VENDEDOR PV ON PV.ID_VENDEDOR = V.ID_VENDEDOR
INNER JOIN PRODUTO          PR ON PR.ID_PRODUTO  = PV.ID_PRODUTO
GROUP  BY V.RAZAO_SOCIAL, V.CNPJ
ORDER  BY VALOR_EM_MERCADORIA DESC;
