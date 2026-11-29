/* =====================================================================
   COMPANY — 01. VIEWS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)
   Pré-requisito: banco company criado pelo script
   ../../Parte1-Indices/scripts/01_company_schema_dados.sql

   Uma view é uma consulta guardada no banco com um nome. Para quem
   consulta, ela se comporta como uma tabela, e por isso pode receber
   permissões próprias (veja 02_usuarios_permissoes.sql). O usuário
   enxerga só o que a view mostra, sem acesso às tabelas de origem.
   ===================================================================== */
USE company;


/* ---------------------------------------------------------------------
   V1. Número de empregados por departamento e localidade
   Atenção: o empregado pertence ao DEPARTAMENTO, não a um local. Um
   departamento com 3 locais (Research) aparece em 3 linhas com o
   mesmo total. Por isso a contagem é feita numa subconsulta por
   departamento e só depois juntada aos locais. Juntar tudo antes de
   contar multiplicaria os empregados pelo número de locais.
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_empregados_por_depto_local AS
SELECT d.Dname       AS departamento,
       l.Dlocation   AS localidade,
       COALESCE(e.qtd, 0) AS qtd_empregados
FROM   department     d
JOIN   dept_locations l ON l.Dnumber = d.Dnumber
LEFT   JOIN (SELECT Dno, COUNT(*) AS qtd
             FROM   employee
             GROUP  BY Dno) e ON e.Dno = d.Dnumber;


/* ---------------------------------------------------------------------
   V2. Lista de departamentos e seus gerentes
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_departamentos_gerentes AS
SELECT d.Dnumber                                 AS num_departamento,
       d.Dname                                   AS departamento,
       CONCAT(g.Fname, ' ', g.Lname)             AS gerente,
       g.Ssn                                     AS ssn_gerente,
       d.Mgr_start_date                          AS gerente_desde,
       TIMESTAMPDIFF(YEAR, d.Mgr_start_date, CURDATE()) AS anos_na_gerencia
FROM   department d
JOIN   employee   g ON g.Ssn = d.Mgr_ssn;


/* ---------------------------------------------------------------------
   V3. Projetos com maior número de empregados
   A coluna "posicao" (RANK) guarda o ranking dentro da própria view.
   O ORDER BY de uma view não é garantido quando ela é usada dentro de
   outra consulta. Com a posição, basta "ORDER BY posicao" ou
   "WHERE posicao = 1" para pegar o projeto com mais gente.
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_projetos_mais_empregados AS
SELECT RANK() OVER (ORDER BY COUNT(w.Essn) DESC)  AS posicao,
       p.Pname                                     AS projeto,
       p.Plocation                                 AS local_projeto,
       COUNT(w.Essn)                               AS qtd_empregados,
       COALESCE(SUM(w.Hours), 0)                   AS horas_semanais
FROM   project  p
LEFT   JOIN works_on w ON w.Pno = p.Pnumber
GROUP  BY p.Pnumber, p.Pname, p.Plocation
ORDER  BY qtd_empregados DESC, p.Pname;


/* ---------------------------------------------------------------------
   V4. Lista de projetos, departamentos e gerentes
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_projetos_departamentos_gerentes AS
SELECT p.Pname                        AS projeto,
       p.Plocation                    AS local_projeto,
       d.Dname                        AS departamento,
       CONCAT(g.Fname, ' ', g.Lname)  AS gerente
FROM   project    p
JOIN   department d ON d.Dnumber = p.Dnum
JOIN   employee   g ON g.Ssn     = d.Mgr_ssn;


/* ---------------------------------------------------------------------
   V5. Quais empregados possuem dependentes, e se são gerentes
   Só entram empregados com pelo menos um dependente (INNER JOIN com a
   contagem de dependentes). "eh_gerente" indica se ele gerencia
   algum departamento.
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_empregados_dependentes_gerentes AS
SELECT CONCAT(e.Fname, ' ', e.Lname)                       AS empregado,
       dep.qtd                                             AS qtd_dependentes,
       CASE WHEN d.Dnumber IS NOT NULL THEN 'Sim' ELSE 'Não' END AS eh_gerente,
       d.Dname                                             AS departamento_gerenciado
FROM   employee e
JOIN   (SELECT Essn, COUNT(*) AS qtd
        FROM   dependent
        GROUP  BY Essn) dep ON dep.Essn = e.Ssn
LEFT   JOIN department d ON d.Mgr_ssn = e.Ssn;


/* ---------------------------------------------------------------------
   V6 (extra). Visão pública dos empregados, para o perfil employee
   Mostra nome, projetos e horas. Não traz salário, SSN, endereço,
   departamento nem gerente. É a única view liberada para quem não é
   gerente.
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW vw_empregados_projetos AS
SELECT CONCAT(e.Fname, ' ', e.Lname)  AS empregado,
       p.Pname                        AS projeto,
       w.Hours                        AS horas_semanais
FROM   employee e
JOIN   works_on w ON w.Essn    = e.Ssn
JOIN   project  p ON p.Pnumber = w.Pno;


/* =====================================================================
   CONSULTANDO AS VIEWS
   ===================================================================== */
SELECT * FROM vw_empregados_por_depto_local       ORDER BY departamento, localidade;
SELECT * FROM vw_departamentos_gerentes           ORDER BY departamento;
SELECT * FROM vw_projetos_mais_empregados         ORDER BY posicao, projeto;
SELECT * FROM vw_projetos_departamentos_gerentes  ORDER BY departamento, projeto;
SELECT * FROM vw_empregados_dependentes_gerentes  ORDER BY empregado;
SELECT * FROM vw_empregados_projetos              ORDER BY empregado, projeto;

-- Projeto(s) com mais empregados
SELECT projeto, qtd_empregados FROM vw_projetos_mais_empregados WHERE posicao = 1;
