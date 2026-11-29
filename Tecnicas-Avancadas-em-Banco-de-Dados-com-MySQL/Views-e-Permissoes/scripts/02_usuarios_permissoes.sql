/* =====================================================================
   COMPANY — 02. USUÁRIOS E PERMISSÕES NAS VIEWS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)
   Rode como root (ou outro usuário com CREATE USER e GRANT OPTION),
   depois do 01_views.sql.

   Perfis:
     gerente  -> lê as tabelas employee e department e TODAS as views.
     employee -> NÃO vê nada de departamentos ou gerentes. Lê só as
                 views de projetos (vw_projetos_mais_empregados e
                 vw_empregados_projetos).

   Como a view consegue mostrar dados de tabelas que o usuário não
   pode ler? Por padrão a view é criada com SQL SECURITY DEFINER: ela
   roda com as permissões de QUEM A CRIOU, não de quem consulta. Basta
   dar SELECT na view; as tabelas por trás continuam fechadas.

   ⚠️ As senhas abaixo são só de exemplo. Troque antes de usar.
   ===================================================================== */
USE company;


/* ---------------------------------------------------------------------
   CRIAÇÃO DOS USUÁRIOS
   'localhost' limita o acesso a conexões feitas no próprio servidor.
   Para liberar a rede, use '%' ou o IP da máquina.
   --------------------------------------------------------------------- */
DROP USER IF EXISTS 'gerente'@'localhost';
DROP USER IF EXISTS 'employee'@'localhost';

CREATE USER 'gerente'@'localhost'  IDENTIFIED BY 'Gerente@2026';
CREATE USER 'employee'@'localhost' IDENTIFIED BY 'Employee@2026';


/* ---------------------------------------------------------------------
   GERENTE: tabelas employee e department + todas as views
   Só SELECT: o gerente consulta, mas não altera a estrutura nem os
   dados. Cada permissão é dada objeto por objeto, e não com
   company.*, para que uma tabela nova não seja liberada sem querer.
   --------------------------------------------------------------------- */
GRANT SELECT ON company.employee                            TO 'gerente'@'localhost';
GRANT SELECT ON company.department                          TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_empregados_por_depto_local       TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_departamentos_gerentes           TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_projetos_mais_empregados         TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_projetos_departamentos_gerentes  TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_empregados_dependentes_gerentes  TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_empregados_projetos              TO 'gerente'@'localhost';


/* ---------------------------------------------------------------------
   EMPLOYEE: só as views sem departamento e sem gerente
   Ficam de fora de propósito: as tabelas (employee tem salário e SSN),
   e as views V1, V2, V4 e V5, que mostram departamentos ou gerentes.
   --------------------------------------------------------------------- */
GRANT SELECT ON company.vw_projetos_mais_empregados  TO 'employee'@'localhost';
GRANT SELECT ON company.vw_empregados_projetos       TO 'employee'@'localhost';


/* ---------------------------------------------------------------------
   CONFERÊNCIA
   --------------------------------------------------------------------- */
SHOW GRANTS FOR 'gerente'@'localhost';
SHOW GRANTS FOR 'employee'@'localhost';


/* =====================================================================
   TESTE (fora deste script)
   Conecte com cada usuário e rode as consultas abaixo:

     mysql -u employee -p company

   -- ✅ funciona
   SELECT * FROM vw_projetos_mais_empregados;
   SELECT * FROM vw_empregados_projetos;

   -- ❌ ERRO 1142: SELECT command denied
   SELECT * FROM vw_departamentos_gerentes;
   SELECT * FROM employee;
   SELECT * FROM department;

     mysql -u gerente -p company

   -- ✅ funciona
   SELECT * FROM vw_departamentos_gerentes;
   SELECT Fname, Lname, Salary FROM employee;

   -- ❌ ERRO 1142: o gerente lê só as tabelas employee e department
   SELECT * FROM project;
   -- ❌ ERRO 1142: o gerente só pode ler, não alterar
   UPDATE employee SET Salary = 99999 WHERE Ssn = '123456789';
   ===================================================================== */


/* ---------------------------------------------------------------------
   PARA REVOGAR / DESFAZER (opcional)
   --------------------------------------------------------------------- */
-- REVOKE SELECT ON company.vw_empregados_projetos FROM 'employee'@'localhost';
-- DROP USER 'gerente'@'localhost', 'employee'@'localhost';
