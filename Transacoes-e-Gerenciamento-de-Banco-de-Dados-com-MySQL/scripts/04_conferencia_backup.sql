/* =====================================================================
   PARTE 3 — CONFERÊNCIA DO BACKUP / RECOVERY
   ---------------------------------------------------------------------
   Rode ANTES do backup e DEPOIS da restauração. Os dois resultados
   precisam ser iguais: mesmas tabelas com o mesmo número de linhas,
   e as mesmas procedures, triggers, eventos e views.
   ===================================================================== */

-- Objetos programáveis de cada banco
SELECT 'PROCEDURE' AS TIPO, ROUTINE_SCHEMA AS BANCO, ROUTINE_NAME AS NOME
FROM   information_schema.ROUTINES
WHERE  ROUTINE_SCHEMA IN ('ecommerce', 'universidade', 'company')
UNION ALL
SELECT 'TRIGGER', TRIGGER_SCHEMA, TRIGGER_NAME
FROM   information_schema.TRIGGERS
WHERE  TRIGGER_SCHEMA IN ('ecommerce', 'universidade', 'company')
UNION ALL
SELECT 'EVENT', EVENT_SCHEMA, EVENT_NAME
FROM   information_schema.EVENTS
WHERE  EVENT_SCHEMA IN ('ecommerce', 'universidade', 'company')
UNION ALL
SELECT 'VIEW', TABLE_SCHEMA, TABLE_NAME
FROM   information_schema.VIEWS
WHERE  TABLE_SCHEMA IN ('ecommerce', 'universidade', 'company')
ORDER  BY BANCO, TIPO, NOME;

-- Linhas das principais tabelas do e-commerce (contagem exata)
SELECT 'CLIENTE'           AS TABELA, COUNT(*) AS LINHAS FROM ecommerce.CLIENTE           UNION ALL
SELECT 'CLIENTE_EXCLUIDO',            COUNT(*)           FROM ecommerce.CLIENTE_EXCLUIDO  UNION ALL
SELECT 'COLABORADOR',                 COUNT(*)           FROM ecommerce.COLABORADOR       UNION ALL
SELECT 'HISTORICO_SALARIO',           COUNT(*)           FROM ecommerce.HISTORICO_SALARIO UNION ALL
SELECT 'PRODUTO',                     COUNT(*)           FROM ecommerce.PRODUTO           UNION ALL
SELECT 'ESTOQUE',                     COUNT(*)           FROM ecommerce.ESTOQUE           UNION ALL
SELECT 'CUPOM',                       COUNT(*)           FROM ecommerce.CUPOM             UNION ALL
SELECT 'PEDIDO',                      COUNT(*)           FROM ecommerce.PEDIDO            UNION ALL
SELECT 'ITEM_PEDIDO',                 COUNT(*)           FROM ecommerce.ITEM_PEDIDO;
