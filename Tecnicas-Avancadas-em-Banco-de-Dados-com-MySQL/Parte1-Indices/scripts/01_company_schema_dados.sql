/* =====================================================================
   COMPANY — 01. ESQUEMA E DADOS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)

   Cenário clássico "company" (Elmasri & Navathe), o mesmo usado nas
   aulas: empregados, departamentos, locais dos departamentos, projetos,
   horas trabalhadas e dependentes.

   Aqui o esquema é criado SÓ com as chaves (PK, FK e UNIQUE). Os índices
   pensados para as consultas ficam no 02_indices_e_queries.sql, para
   que dê para comparar o EXPLAIN antes e depois.
   ===================================================================== */

DROP DATABASE IF EXISTS company;
CREATE DATABASE company DEFAULT CHARACTER SET utf8mb4;
USE company;


/* ---------------------------------------------------------------------
   TABELAS
   --------------------------------------------------------------------- */
CREATE TABLE employee (
    Fname      VARCHAR(15)   NOT NULL,
    Minit      CHAR(1),
    Lname      VARCHAR(15)   NOT NULL,
    Ssn        CHAR(9)       NOT NULL,
    Bdate      DATE,
    Address    VARCHAR(50),
    Sex        CHAR(1),
    Salary     DECIMAL(10,2),
    Super_ssn  CHAR(9),
    Dno        INT           NOT NULL DEFAULT 1,

    CONSTRAINT pk_employee        PRIMARY KEY (Ssn),
    CONSTRAINT chk_salary_employee CHECK (Salary > 2000.0)
);

CREATE TABLE department (
    Dname             VARCHAR(15) NOT NULL,
    Dnumber           INT         NOT NULL,
    Mgr_ssn           CHAR(9)     NOT NULL,
    Mgr_start_date    DATE,
    Dept_create_date  DATE,

    CONSTRAINT pk_department    PRIMARY KEY (Dnumber),
    CONSTRAINT uk_department    UNIQUE (Dname),
    CONSTRAINT chk_date_dept    CHECK (Dept_create_date < Mgr_start_date)
);

CREATE TABLE dept_locations (
    Dnumber    INT         NOT NULL,
    Dlocation  VARCHAR(15) NOT NULL,

    CONSTRAINT pk_dept_locations  PRIMARY KEY (Dnumber, Dlocation)
);

CREATE TABLE project (
    Pname      VARCHAR(15) NOT NULL,
    Pnumber    INT         NOT NULL,
    Plocation  VARCHAR(15),
    Dnum       INT         NOT NULL,

    CONSTRAINT pk_project       PRIMARY KEY (Pnumber),
    CONSTRAINT uk_project       UNIQUE (Pname)
);

CREATE TABLE works_on (
    Essn   CHAR(9)       NOT NULL,
    Pno    INT           NOT NULL,
    Hours  DECIMAL(3,1)  NOT NULL,

    CONSTRAINT pk_works_on  PRIMARY KEY (Essn, Pno)
);

CREATE TABLE dependent (
    Essn            CHAR(9)     NOT NULL,
    Dependent_name  VARCHAR(15) NOT NULL,
    Sex             CHAR(1),
    Bdate           DATE,
    Relationship    VARCHAR(8),

    CONSTRAINT pk_dependent  PRIMARY KEY (Essn, Dependent_name)
);


/* ---------------------------------------------------------------------
   DADOS (base do livro, com alguns empregados a mais para que os
   departamentos não fiquem com tamanhos parecidos)
   --------------------------------------------------------------------- */
INSERT INTO employee VALUES
    ('John',     'B', 'Smith',   '123456789', '1965-01-09', '731 Fondren, Houston, TX',   'M', 30000, '333445555', 5),
    ('Franklin', 'T', 'Wong',    '333445555', '1955-12-08', '638 Voss, Houston, TX',      'M', 40000, '888665555', 5),
    ('Alicia',   'J', 'Zelaya',  '999887777', '1968-01-19', '3321 Castle, Spring, TX',    'F', 25000, '987654321', 4),
    ('Jennifer', 'S', 'Wallace', '987654321', '1941-06-20', '291 Berry, Bellaire, TX',    'F', 43000, '888665555', 4),
    ('Ramesh',   'K', 'Narayan', '666884444', '1962-09-15', '975 Fire Oak, Humble, TX',   'M', 38000, '333445555', 5),
    ('Joyce',    'A', 'English', '453453453', '1972-07-31', '5631 Rice, Houston, TX',     'F', 25000, '333445555', 5),
    ('Ahmad',    'V', 'Jabbar',  '987987987', '1969-03-29', '980 Dallas, Houston, TX',    'M', 25000, '987654321', 4),
    ('James',    'E', 'Borg',    '888665555', '1937-11-10', '450 Stone, Houston, TX',     'M', 55000, NULL,        1),
    ('Laura',    'M', 'Diaz',    '111222333', '1985-04-12', '120 Main, Sugarland, TX',    'F', 32000, '333445555', 5),
    ('Peter',    'R', 'Hall',    '444555666', '1990-08-03', '77 Lake, Stafford, TX',      'M', 27000, '987654321', 4);

INSERT INTO department VALUES
    ('Research',       5, '333445555', '1988-05-22', '1986-05-22'),
    ('Administration', 4, '987654321', '1995-01-01', '1994-01-01'),
    ('Headquarters',   1, '888665555', '1981-06-19', '1980-06-19');

INSERT INTO dept_locations VALUES
    (1, 'Houston'),
    (4, 'Stafford'),
    (5, 'Bellaire'),
    (5, 'Sugarland'),
    (5, 'Houston');

INSERT INTO project VALUES
    ('ProductX',        1,  'Bellaire',  5),
    ('ProductY',        2,  'Sugarland', 5),
    ('ProductZ',        3,  'Houston',   5),
    ('Computerization', 10, 'Stafford',  4),
    ('Reorganization',  20, 'Houston',   1),
    ('Newbenefits',     30, 'Stafford',  4);

INSERT INTO works_on VALUES
    ('123456789', 1, 32.5), ('123456789', 2,  7.5),
    ('666884444', 3, 40.0),
    ('453453453', 1, 20.0), ('453453453', 2, 20.0),
    ('333445555', 2, 10.0), ('333445555', 3, 10.0), ('333445555', 10, 10.0), ('333445555', 20, 10.0),
    ('999887777', 30, 30.0), ('999887777', 10, 10.0),
    ('987987987', 10, 35.0), ('987987987', 30,  5.0),
    ('987654321', 30, 20.0), ('987654321', 20, 15.0),
    ('888665555', 20, 0.0),
    ('111222333', 1, 40.0),
    ('444555666', 30, 40.0);

INSERT INTO dependent VALUES
    ('333445555', 'Alice',     'F', '1986-04-05', 'Daughter'),
    ('333445555', 'Theodore',  'M', '1983-10-25', 'Son'),
    ('333445555', 'Joy',       'F', '1958-05-03', 'Spouse'),
    ('987654321', 'Abner',     'M', '1942-02-28', 'Spouse'),
    ('123456789', 'Michael',   'M', '1988-01-04', 'Son'),
    ('123456789', 'Alice',     'F', '1988-12-30', 'Daughter'),
    ('123456789', 'Elizabeth', 'F', '1967-05-05', 'Spouse');


/* ---------------------------------------------------------------------
   CHAVES ESTRANGEIRAS
   Adicionadas depois dos dados porque employee e department se
   referenciam mutuamente (Dno <-> Mgr_ssn).

   Atenção: no InnoDB, toda FK PRECISA de um índice na coluna. Se não
   existir nenhum, o MySQL cria um sozinho, com o nome da constraint.
   Isso é discutido no 02_indices_e_queries.sql.
   --------------------------------------------------------------------- */
ALTER TABLE employee
    ADD CONSTRAINT fk_employee_super FOREIGN KEY (Super_ssn) REFERENCES employee (Ssn)
        ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_employee_dept  FOREIGN KEY (Dno) REFERENCES department (Dnumber)
        ON UPDATE CASCADE;

ALTER TABLE department
    ADD CONSTRAINT fk_department_mgr FOREIGN KEY (Mgr_ssn) REFERENCES employee (Ssn)
        ON UPDATE CASCADE;

ALTER TABLE dept_locations
    ADD CONSTRAINT fk_dept_locations FOREIGN KEY (Dnumber) REFERENCES department (Dnumber)
        ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE project
    ADD CONSTRAINT fk_project_dept FOREIGN KEY (Dnum) REFERENCES department (Dnumber)
        ON UPDATE CASCADE;

ALTER TABLE works_on
    ADD CONSTRAINT fk_works_on_emp  FOREIGN KEY (Essn) REFERENCES employee (Ssn),
    ADD CONSTRAINT fk_works_on_proj FOREIGN KEY (Pno)  REFERENCES project (Pnumber);

ALTER TABLE dependent
    ADD CONSTRAINT fk_dependent_emp FOREIGN KEY (Essn) REFERENCES employee (Ssn)
        ON DELETE CASCADE;
