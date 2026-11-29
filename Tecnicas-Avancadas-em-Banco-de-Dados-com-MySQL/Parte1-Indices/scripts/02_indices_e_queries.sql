/* =====================================================================
   COMPANY — 02. ÍNDICES E QUERIES
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)
   Rode depois do 01_company_schema_dados.sql.

   Critérios usados para decidir cada índice (pedidos no desafio):
     1. Quais dados são mais acessados  -> colunas usadas em JOIN,
        WHERE, GROUP BY e ORDER BY das três perguntas.
     2. Quais dados são mais relevantes -> departamento do empregado
        e cidade do departamento, que são o centro das perguntas.

   Regra geral: índice acelera a LEITURA, mas cada INSERT/UPDATE/DELETE
   também precisa atualizar todos os índices da tabela. Por isso só
   entram os que uma consulta realmente usa, e nenhum repetido.
   ===================================================================== */
USE company;


/* ---------------------------------------------------------------------
   0. O QUE JÁ EXISTE
   PKs e UNIQUEs já são índices. Além disso, o InnoDB cria um índice
   automático para cada FK que não tenha um (fk_employee_dept, etc.).
   Antes de criar qualquer índice, vale olhar o que já está lá.
   --------------------------------------------------------------------- */
SELECT TABLE_NAME,
       INDEX_NAME,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS COLUNAS,
       INDEX_TYPE
FROM   information_schema.STATISTICS
WHERE  TABLE_SCHEMA = 'company'
GROUP  BY TABLE_NAME, INDEX_NAME, INDEX_TYPE
ORDER  BY TABLE_NAME, INDEX_NAME;


/* =====================================================================
   1. CRIAÇÃO DOS ÍNDICES
   ===================================================================== */

/* ---------------------------------------------------------------------
   ÍNDICE 1: employee (Dno, Lname, Fname)
   Tipo: B-TREE composto
   Usado por: P1 (contagem por departamento) e P3 (empregados por
              departamento, ordenados pelo nome).

   Por quê:
   - Dno é a coluna mais acessada do cenário: é por ela que o empregado
     se liga ao departamento, e as perguntas 1 e 3 agrupam por ela.
   - Lname e Fname entram depois de Dno para que, dentro de cada
     departamento, os empregados já saiam em ordem alfabética.
   - No InnoDB, todo índice secundário já carrega a PK (Ssn). Assim a
     P1 conta empregados lendo SÓ o índice, sem abrir a tabela
     (índice de cobertura).
   - B-TREE, e não HASH, porque o índice precisa servir para ordenar e
     para buscar por prefixo (só Dno). Hash só serve para igualdade
     exata da chave inteira.
   --------------------------------------------------------------------- */
CREATE INDEX idx_employee_dept_nome ON employee (Dno, Lname, Fname);

/* E o índice automático da FK (fk_employee_dept, só em Dno)?
   Ele virou redundante: qualquer busca por Dno pode usar o índice
   acima, que começa por Dno (regra do prefixo à esquerda). O próprio
   InnoDB percebe isso e APAGA o índice automático sozinho, porque o
   novo índice já atende a FK. Não é preciso nenhum DROP.
   A consulta abaixo confirma: para employee, sobram só PRIMARY,
   fk_employee_super e idx_employee_dept_nome. */
SELECT INDEX_NAME,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS COLUNAS
FROM   information_schema.STATISTICS
WHERE  TABLE_SCHEMA = 'company' AND TABLE_NAME = 'employee'
GROUP  BY INDEX_NAME;


/* ---------------------------------------------------------------------
   ÍNDICE 2: dept_locations (Dlocation, Dnumber)
   Tipo: B-TREE composto
   Usado por: P2 (departamentos por cidade).

   Por quê:
   - A PK desta tabela é (Dnumber, Dlocation). Ela é ótima para "onde
     fica o departamento X?", mas não ajuda em "quais departamentos
     estão na cidade Y?": a cidade é a SEGUNDA coluna, e o B-tree só
     é aproveitado a partir da primeira (prefixo à esquerda).
   - Invertendo a ordem, a consulta por cidade passa a ser uma busca
     direta no índice, já agrupada e ordenada por cidade.
   - O índice contém as duas colunas da tabela, então a consulta nem
     precisa ler a tabela (índice de cobertura).
   --------------------------------------------------------------------- */
ALTER TABLE dept_locations ADD INDEX idx_dept_locations_cidade (Dlocation, Dnumber);


/* ---------------------------------------------------------------------
   ÍNDICES QUE NÃO FORAM CRIADOS (e por quê)

   - department (Dnumber): já é a PK. Todas as junções com department
     usam a PK.
   - department (Dname): já tem índice UNIQUE (uk_department).
   - Índices HASH: no InnoDB, que é o motor padrão do MySQL, "USING
     HASH" é aceito na sintaxe mas IGNORADO; o índice criado é B-TREE
     do mesmo jeito. Hash de verdade só existe no motor MEMORY, que
     perde os dados quando o servidor reinicia. Por isso não faz
     sentido aqui. O InnoDB tem o "Adaptive Hash Index", que ele monta
     sozinho em memória para as buscas mais repetidas.
   - Salary, Bdate, Address, Sex: nenhuma das perguntas filtra ou
     ordena por elas. Criar índice "por garantia" só pesaria nas
     escritas.
   - Colunas com poucos valores distintos (como Sex, com só M/F) quase
     nunca compensam: o índice descarta pouca coisa e o otimizador
     prefere ler a tabela inteira.
   --------------------------------------------------------------------- */


/* =====================================================================
   2. QUERIES — UMA PARA CADA PERGUNTA
   ===================================================================== */

/* ---------------------------------------------------------------------
   P1. Qual o departamento com maior número de pessoas?
   Usa: idx_employee_dept_nome (contagem por Dno direto no índice)
   Detalhe: o HAVING compara com o maior total, em vez de usar
   LIMIT 1. Assim, se dois departamentos empatarem, os dois aparecem.
   --------------------------------------------------------------------- */
SELECT d.Dname   AS departamento,
       COUNT(*)  AS qtd_empregados
FROM   employee   e
JOIN   department d ON d.Dnumber = e.Dno
GROUP  BY d.Dnumber, d.Dname
HAVING COUNT(*) = (SELECT MAX(qtd)
                   FROM   (SELECT COUNT(*) AS qtd
                           FROM   employee
                           GROUP  BY Dno) AS t);


/* ---------------------------------------------------------------------
   P2. Quais são os departamentos por cidade?
   Usa: idx_dept_locations_cidade
   Duas versões: uma linha por par cidade/departamento e um resumo
   com os departamentos de cada cidade numa linha só.
   --------------------------------------------------------------------- */
-- P2a. Lista
SELECT l.Dlocation AS cidade,
       d.Dname     AS departamento
FROM   dept_locations l
JOIN   department     d ON d.Dnumber = l.Dnumber
ORDER  BY l.Dlocation, d.Dname;

-- P2b. Resumo por cidade
SELECT l.Dlocation                                              AS cidade,
       COUNT(*)                                                 AS qtd_departamentos,
       GROUP_CONCAT(d.Dname ORDER BY d.Dname SEPARATOR ', ')    AS departamentos
FROM   dept_locations l
JOIN   department     d ON d.Dnumber = l.Dnumber
GROUP  BY l.Dlocation
ORDER  BY l.Dlocation;

-- P2c. Exemplo de busca por UMA cidade, que é onde o índice mais ajuda
SELECT d.Dname AS departamento
FROM   dept_locations l
JOIN   department     d ON d.Dnumber = l.Dnumber
WHERE  l.Dlocation = 'Houston';


/* ---------------------------------------------------------------------
   P3. Relação de empregados por departamento
   Usa: idx_employee_dept_nome (busca por Dno, já em ordem de nome)
   --------------------------------------------------------------------- */
SELECT d.Dname                                          AS departamento,
       CONCAT(e.Fname, ' ', e.Minit, '. ', e.Lname)     AS empregado,
       e.Salary                                         AS salario
FROM   department d
JOIN   employee   e ON e.Dno = d.Dnumber
ORDER  BY d.Dname, e.Lname, e.Fname;


/* =====================================================================
   3. CONFERINDO SE OS ÍNDICES SÃO USADOS
   ---------------------------------------------------------------------
   Na coluna "key" do EXPLAIN aparece o índice escolhido, e
   "Using index" em "Extra" indica que a consulta foi respondida só com
   o índice, sem ler a tabela.
   Com poucas linhas, o otimizador às vezes prefere ler a tabela
   inteira, porque é mais barato que usar o índice. Isso é esperado:
   o ganho aparece quando a tabela cresce.
   ===================================================================== */
EXPLAIN
SELECT Dno, COUNT(*) FROM employee GROUP BY Dno;

EXPLAIN
SELECT l.Dlocation, d.Dname
FROM   dept_locations l
JOIN   department     d ON d.Dnumber = l.Dnumber
WHERE  l.Dlocation = 'Houston';

EXPLAIN
SELECT d.Dname, e.Fname, e.Lname
FROM   department d
JOIN   employee   e ON e.Dno = d.Dnumber
ORDER  BY d.Dname, e.Lname, e.Fname;


/* =====================================================================
   4. PARA DESFAZER (opcional)
   ===================================================================== */
-- DROP INDEX idx_dept_locations_cidade ON dept_locations;
-- DROP INDEX idx_employee_dept_nome ON employee;
--   ^ o MySQL recusa (erro 1553) enquanto ele for o único índice que atende a
--     FK de Dno. Antes, crie de novo um índice simples: CREATE INDEX idx_employee_dno ON employee (Dno);
