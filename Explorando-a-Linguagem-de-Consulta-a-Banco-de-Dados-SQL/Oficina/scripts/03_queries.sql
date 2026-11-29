/* =====================================================================
   OFICINA MECÂNICA — 03. QUERIES DE TESTE
   ---------------------------------------------------------------------
   Cada query responde a uma PERGUNTA de negócio. A linha "Cláusulas"
   indica quais tópicos exigidos pelo desafio ela cobre:
     SELECT · WHERE · atributo derivado · ORDER BY · HAVING · JOIN

   As queries que dependem da data de hoje (Q04, Q09) usam GETDATE().
   Os resultados esperados no README consideram hoje = 29/11/2026.
   ===================================================================== */
USE OFICINA;
GO


/* ---------------------------------------------------------------------
   Q01. Qual é a tabela de preços de mão de obra da oficina?
   Cláusulas: SELECT simples
   --------------------------------------------------------------------- */
SELECT ID_SERVICO, TIPO, DESCRICAO, VALOR
FROM   SERVICOS;


/* ---------------------------------------------------------------------
   Q02. Quais veículos Onix estão cadastrados?
   Cláusulas: SELECT, WHERE
   --------------------------------------------------------------------- */
SELECT PLACA, MODELO, COR, ANO
FROM   VEICULOS
WHERE  MODELO LIKE '%Onix%';


/* ---------------------------------------------------------------------
   Q03. Quais OS ainda estão em aberto, da mais antiga para a mais nova?
   Cláusulas: SELECT, WHERE, ORDER BY
   --------------------------------------------------------------------- */
SELECT OS_ID, STATUS, DT_EMISSAO, DT_PREVISTA
FROM   ORDEM_SERVICO
WHERE  STATUS NOT IN ('CONCLUIDA', 'CANCELADA')
ORDER  BY DT_EMISSAO;


/* ---------------------------------------------------------------------
   Q04. Qual a idade de cada veículo, e em que faixa ele se encaixa?
   Cláusulas: SELECT, atributo derivado (idade e CASE), ORDER BY
   --------------------------------------------------------------------- */
SELECT PLACA,
       MODELO,
       ANO,
       YEAR(GETDATE()) - ANO                       AS IDADE_ANOS,
       CASE
           WHEN YEAR(GETDATE()) - ANO <= 5  THEN 'Seminovo'
           WHEN YEAR(GETDATE()) - ANO <= 10 THEN 'Usado'
           ELSE 'Antigo'
       END                                         AS FAIXA
FROM   VEICULOS
ORDER  BY IDADE_ANOS DESC;


/* ---------------------------------------------------------------------
   Q05. Qual o valor de cada OS (mão de obra + peças)?
   Cláusulas: JOIN, atributo derivado, ORDER BY
   Detalhe: cada parte é somada numa subconsulta própria ANTES do JOIN.
   Ligar SERVICOS_APLICADOS e ORDEM_PECAS à OS no mesmo JOIN repetiria
   cada serviço para cada peça, multiplicando os valores.
   --------------------------------------------------------------------- */
SELECT OS.OS_ID,
       OS.STATUS,
       ISNULL(S.MAO_DE_OBRA, 0)                       AS MAO_DE_OBRA,
       ISNULL(P.PECAS, 0)                             AS PECAS,
       ISNULL(S.MAO_DE_OBRA, 0) + ISNULL(P.PECAS, 0)  AS VALOR_TOTAL
FROM   ORDEM_SERVICO OS
LEFT   JOIN (SELECT OS_ID, SUM(VALOR_COBRADO) AS MAO_DE_OBRA
             FROM   SERVICOS_APLICADOS
             GROUP  BY OS_ID) S ON S.OS_ID = OS.OS_ID
LEFT   JOIN (SELECT OS_ID, SUM(QTDE * VALOR_UNITARIO) AS PECAS
             FROM   ORDEM_PECAS
             GROUP  BY OS_ID) P ON P.OS_ID = OS.OS_ID
ORDER  BY VALOR_TOTAL DESC;


/* ---------------------------------------------------------------------
   Q06. Quantas OS cada cliente já abriu (inclusive quem nunca abriu)?
   Cláusulas: LEFT JOIN, GROUP BY, ORDER BY
   --------------------------------------------------------------------- */
SELECT C.NOME,
       COUNT(OS.OS_ID)  AS QTD_OS
FROM   CLIENTE C
LEFT   JOIN VEICULOS V       ON V.ID_CLIENTE  = C.ID_CLIENTE
LEFT   JOIN ORDEM_SERVICO OS ON OS.ID_VEICULO = V.ID_VEICULO
GROUP  BY C.NOME
ORDER  BY QTD_OS DESC, C.NOME;


/* ---------------------------------------------------------------------
   Q07. Quais clientes já gastaram mais de R$ 600 em OS concluídas?
   Cláusulas: JOIN, WHERE, HAVING, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT C.NOME,
       COUNT(*)            AS OS_CONCLUIDAS,
       SUM(VO.VALOR_TOTAL) AS TOTAL_GASTO
FROM   CLIENTE C
JOIN   VEICULOS V       ON V.ID_CLIENTE  = C.ID_CLIENTE
JOIN   ORDEM_SERVICO OS ON OS.ID_VEICULO = V.ID_VEICULO
JOIN   VW_VALOR_OS VO   ON VO.OS_ID      = OS.OS_ID
WHERE  OS.STATUS = 'CONCLUIDA'
GROUP  BY C.NOME
HAVING SUM(VO.VALOR_TOTAL) > 600
ORDER  BY TOTAL_GASTO DESC;


/* ---------------------------------------------------------------------
   Q08. Quais OS foram concluídas depois do prazo, e com quantos dias
        de atraso?
   Cláusulas: JOIN, WHERE, atributo derivado (DATEDIFF), ORDER BY
   --------------------------------------------------------------------- */
SELECT OS.OS_ID,
       C.NOME                                          AS CLIENTE,
       V.MODELO,
       OS.DT_PREVISTA,
       OS.DT_CONCLUSAO,
       DATEDIFF(DAY, OS.DT_PREVISTA, OS.DT_CONCLUSAO)  AS DIAS_ATRASO
FROM   ORDEM_SERVICO OS
JOIN   VEICULOS V ON V.ID_VEICULO = OS.ID_VEICULO
JOIN   CLIENTE  C ON C.ID_CLIENTE = V.ID_CLIENTE
WHERE  OS.STATUS = 'CONCLUIDA'
  AND  OS.DT_CONCLUSAO > OS.DT_PREVISTA
ORDER  BY DIAS_ATRASO DESC;


/* ---------------------------------------------------------------------
   Q09. Quais OS em aberto já passaram do prazo? Quem é o cliente e
        qual equipe está com o carro? (lista para ligar ao cliente)
   Cláusulas: JOIN, WHERE, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT OS.OS_ID,
       C.NOME                                                    AS CLIENTE,
       C.TELEFONE,
       V.PLACA,
       E.NOME_EQUIPE,
       OS.DT_PREVISTA,
       DATEDIFF(DAY, OS.DT_PREVISTA, CAST(GETDATE() AS DATE))   AS DIAS_VENCIDA
FROM   ORDEM_SERVICO OS
JOIN   VEICULOS V ON V.ID_VEICULO = OS.ID_VEICULO
JOIN   CLIENTE  C ON C.ID_CLIENTE = V.ID_CLIENTE
JOIN   EQUIPE   E ON E.ID_EQUIPE  = OS.ID_EQUIPE
WHERE  OS.STATUS IN ('AUTORIZADA', 'EM_EXECUCAO')
  AND  OS.DT_PREVISTA < CAST(GETDATE() AS DATE)
ORDER  BY DIAS_VENCIDA DESC;


/* ---------------------------------------------------------------------
   Q10. Quem faz parte de cada equipe?
   Cláusulas: JOIN, GROUP BY, ORDER BY (STRING_AGG junta os nomes)
   --------------------------------------------------------------------- */
SELECT E.NOME_EQUIPE,
       COUNT(*)                                                    AS QTD_MECANICOS,
       STRING_AGG(M.NOME, ', ') WITHIN GROUP (ORDER BY M.NOME)     AS MECANICOS
FROM   EQUIPE E
JOIN   EQUIPE_MECANICO EM ON EM.ID_EQUIPE  = E.ID_EQUIPE
JOIN   MECANICO M         ON M.ID_MECANICO = EM.ID_MECANICO
GROUP  BY E.NOME_EQUIPE
ORDER  BY E.NOME_EQUIPE;


/* ---------------------------------------------------------------------
   Q11. Algum mecânico está em mais de uma equipe?
   Cláusulas: JOIN, GROUP BY, HAVING
   --------------------------------------------------------------------- */
SELECT M.NOME,
       M.ESPECIALIDADE,
       COUNT(*)  AS QTD_EQUIPES
FROM   MECANICO M
JOIN   EQUIPE_MECANICO EM ON EM.ID_MECANICO = M.ID_MECANICO
GROUP  BY M.NOME, M.ESPECIALIDADE
HAVING COUNT(*) > 1;


/* ---------------------------------------------------------------------
   Q12. Algum mecânico ainda não foi colocado em nenhuma equipe?
   Cláusulas: LEFT JOIN, WHERE ... IS NULL
   --------------------------------------------------------------------- */
SELECT M.ID_MECANICO, M.NOME, M.ESPECIALIDADE
FROM   MECANICO M
LEFT   JOIN EQUIPE_MECANICO EM ON EM.ID_MECANICO = M.ID_MECANICO
WHERE  EM.ID_EQUIPE_MEC IS NULL;


/* ---------------------------------------------------------------------
   Q13. Quanto cada equipe faturou em OS concluídas, separando mão de
        obra e peças?
   Cláusulas: JOIN, WHERE, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT E.NOME_EQUIPE,
       COUNT(*)              AS OS_CONCLUIDAS,
       SUM(VO.MAO_DE_OBRA)   AS MAO_DE_OBRA,
       SUM(VO.PECAS)         AS PECAS,
       SUM(VO.VALOR_TOTAL)   AS FATURAMENTO
FROM   EQUIPE E
JOIN   ORDEM_SERVICO OS ON OS.ID_EQUIPE = E.ID_EQUIPE
JOIN   VW_VALOR_OS VO   ON VO.OS_ID     = OS.OS_ID
WHERE  OS.STATUS = 'CONCLUIDA'
GROUP  BY E.NOME_EQUIPE
ORDER  BY FATURAMENTO DESC;


/* ---------------------------------------------------------------------
   Q14. Quais serviços foram executados mais de uma vez (sem contar
        OS canceladas)?
   Cláusulas: JOIN, WHERE, HAVING, ORDER BY
   --------------------------------------------------------------------- */
SELECT S.DESCRICAO,
       COUNT(*)              AS VEZES_EXECUTADO,
       SUM(SA.VALOR_COBRADO) AS TOTAL_COBRADO
FROM   SERVICOS S
JOIN   SERVICOS_APLICADOS SA ON SA.ID_SERVICO = S.ID_SERVICO
JOIN   ORDEM_SERVICO OS      ON OS.OS_ID      = SA.OS_ID
WHERE  OS.STATUS <> 'CANCELADA'
GROUP  BY S.DESCRICAO
HAVING COUNT(*) > 1
ORDER  BY VEZES_EXECUTADO DESC, S.DESCRICAO;


/* ---------------------------------------------------------------------
   Q15. Quais peças mais saem, em quantidade e em valor?
   Cláusulas: JOIN, WHERE, atributo derivado, ORDER BY
   --------------------------------------------------------------------- */
SELECT P.DESCRICAO,
       SUM(OP.QTDE)                     AS QTD_TOTAL,
       SUM(OP.QTDE * OP.VALOR_UNITARIO) AS VALOR_TOTAL
FROM   PECA_CONSERTO P
JOIN   ORDEM_PECAS OP   ON OP.ID_PECA = P.ID_PECA
JOIN   ORDEM_SERVICO OS ON OS.OS_ID   = OP.OS_ID
WHERE  OS.STATUS <> 'CANCELADA'
GROUP  BY P.DESCRICAO
ORDER  BY QTD_TOTAL DESC, VALOR_TOTAL DESC;


/* ---------------------------------------------------------------------
   Q16. Alguma peça foi cobrada numa OS por preço diferente do atual?
   Cláusulas: JOIN, WHERE, atributo derivado (diferença)
   --------------------------------------------------------------------- */
SELECT OP.OS_ID,
       P.DESCRICAO,
       OP.VALOR_UNITARIO            AS PRECO_NA_OS,
       P.VALOR                      AS PRECO_ATUAL,
       P.VALOR - OP.VALOR_UNITARIO  AS DIFERENCA
FROM   ORDEM_PECAS OP
JOIN   PECA_CONSERTO P ON P.ID_PECA = OP.ID_PECA
WHERE  OP.VALOR_UNITARIO <> P.VALOR;


/* ---------------------------------------------------------------------
   Q17. Quais serviços e peças do catálogo nunca foram usados?
   Cláusulas: LEFT JOIN, WHERE ... IS NULL, UNION ALL, ORDER BY
   --------------------------------------------------------------------- */
SELECT 'Serviço' AS ITEM, S.DESCRICAO, S.VALOR
FROM   SERVICOS S
LEFT   JOIN SERVICOS_APLICADOS SA ON SA.ID_SERVICO = S.ID_SERVICO
WHERE  SA.ID_SERV_APLIC IS NULL

UNION ALL

SELECT 'Peça', P.DESCRICAO, P.VALOR
FROM   PECA_CONSERTO P
LEFT   JOIN ORDEM_PECAS OP ON OP.ID_PECA = P.ID_PECA
WHERE  OP.UniqueID IS NULL
ORDER  BY VALOR DESC;


/* ---------------------------------------------------------------------
   Q18. Qual o ticket médio e o tempo médio de execução das OS
        concluídas?
   Cláusulas: JOIN, WHERE, atributo derivado (AVG, DATEDIFF)
   Detalhe: DATEDIFF devolve INT, e AVG de INT descarta os decimais.
   Por isso o "* 1.0" antes da média.
   --------------------------------------------------------------------- */
SELECT COUNT(*)                                                         AS OS_CONCLUIDAS,
       CAST(AVG(VO.VALOR_TOTAL) AS DECIMAL(10,2))                       AS TICKET_MEDIO,
       CAST(AVG(DATEDIFF(DAY, OS.DT_EMISSAO, OS.DT_CONCLUSAO) * 1.0)
            AS DECIMAL(5,1))                                            AS DIAS_MEDIOS_EXECUCAO
FROM   ORDEM_SERVICO OS
JOIN   VW_VALOR_OS VO ON VO.OS_ID = OS.OS_ID
WHERE  OS.STATUS = 'CONCLUIDA';


/* ---------------------------------------------------------------------
   Q19. Qual o histórico completo do veículo de placa QJX1A23?
        (quando veio, qual equipe atendeu, o que foi feito e quanto custou)
   Cláusulas: JOIN entre 6 tabelas + view, WHERE, ORDER BY
   --------------------------------------------------------------------- */
SELECT V.PLACA,
       V.MODELO,
       C.NOME                                                         AS DONO,
       OS.OS_ID,
       OS.DT_EMISSAO,
       OS.STATUS,
       E.NOME_EQUIPE,
       STRING_AGG(S.DESCRICAO, ' + ') WITHIN GROUP (ORDER BY S.DESCRICAO) AS SERVICOS,
       VO.VALOR_TOTAL
FROM   VEICULOS V
JOIN   CLIENTE C             ON C.ID_CLIENTE  = V.ID_CLIENTE
JOIN   ORDEM_SERVICO OS      ON OS.ID_VEICULO = V.ID_VEICULO
JOIN   EQUIPE E              ON E.ID_EQUIPE   = OS.ID_EQUIPE
JOIN   VW_VALOR_OS VO        ON VO.OS_ID      = OS.OS_ID
LEFT   JOIN SERVICOS_APLICADOS SA ON SA.OS_ID = OS.OS_ID
LEFT   JOIN SERVICOS S            ON S.ID_SERVICO = SA.ID_SERVICO
WHERE  V.PLACA = 'QJX1A23'
GROUP  BY V.PLACA, V.MODELO, C.NOME, OS.OS_ID, OS.DT_EMISSAO, OS.STATUS,
          E.NOME_EQUIPE, VO.VALOR_TOTAL
ORDER  BY OS.DT_EMISSAO;


/* ---------------------------------------------------------------------
   Q20. Quais OS estão aguardando autorização mas ainda não têm nenhum
        serviço nem peça orçados (o cliente não tem o que autorizar)?
   Cláusulas: JOIN, WHERE, NOT EXISTS
   --------------------------------------------------------------------- */
SELECT OS.OS_ID, C.NOME AS CLIENTE, V.MODELO, V.DEFEITO, OS.DT_EMISSAO
FROM   ORDEM_SERVICO OS
JOIN   VEICULOS V ON V.ID_VEICULO = OS.ID_VEICULO
JOIN   CLIENTE  C ON C.ID_CLIENTE = V.ID_CLIENTE
WHERE  OS.STATUS = 'AGUARDANDO_AUTORIZACAO'
  AND  NOT EXISTS (SELECT 1 FROM SERVICOS_APLICADOS SA WHERE SA.OS_ID = OS.OS_ID)
  AND  NOT EXISTS (SELECT 1 FROM ORDEM_PECAS OP        WHERE OP.OS_ID = OS.OS_ID);
