/* =====================================================================
   UNIVERSIDADE — PROCEDURE DE MANIPULAÇÃO DE DADOS
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46 e no MariaDB 10.11)

   O script:
     1. cria o banco "universidade" com um esquema enxuto
        (curso, aluno, disciplina, matricula) e dados de teste;
     2. cria a procedure sp_aluno, que consulta, insere, atualiza e
        remove alunos conforme a variável de controle p_acao;
     3. chama a procedure para cada ação.

   Variável de controle (p_acao):
     1 = SELECT  (consulta: um aluno pelo id, ou todos se p_id for NULL)
     2 = INSERT
     3 = UPDATE  (só altera os campos enviados; NULL mantém o valor atual)
     4 = DELETE
   ===================================================================== */

DROP DATABASE IF EXISTS universidade;
CREATE DATABASE universidade DEFAULT CHARACTER SET utf8mb4;
USE universidade;   -- selecionar o banco ANTES de criar a procedure


/* ---------------------------------------------------------------------
   ESQUEMA
   --------------------------------------------------------------------- */
CREATE TABLE curso (
    id_curso  INT AUTO_INCREMENT PRIMARY KEY,
    nome      VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE aluno (
    id_aluno       INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    data_ingresso  DATE         NOT NULL,
    id_curso       INT          NOT NULL,
    CONSTRAINT fk_aluno_curso FOREIGN KEY (id_curso) REFERENCES curso (id_curso)
);

CREATE TABLE disciplina (
    id_disciplina  INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(80) NOT NULL,
    carga_horaria  INT         NOT NULL,
    id_curso       INT         NOT NULL,
    CONSTRAINT fk_disciplina_curso FOREIGN KEY (id_curso) REFERENCES curso (id_curso)
);

-- Ao remover um aluno, as matrículas dele saem junto (ON DELETE CASCADE)
CREATE TABLE matricula (
    id_aluno       INT          NOT NULL,
    id_disciplina  INT          NOT NULL,
    semestre       CHAR(6)      NOT NULL,   -- ex.: 2026-2
    nota           DECIMAL(4,2),
    PRIMARY KEY (id_aluno, id_disciplina, semestre),
    CONSTRAINT fk_matricula_aluno      FOREIGN KEY (id_aluno)      REFERENCES aluno (id_aluno) ON DELETE CASCADE,
    CONSTRAINT fk_matricula_disciplina FOREIGN KEY (id_disciplina) REFERENCES disciplina (id_disciplina)
);


/* ---------------------------------------------------------------------
   DADOS DE TESTE
   --------------------------------------------------------------------- */
INSERT INTO curso (nome) VALUES
    ('Ciência da Computação'),   -- 1
    ('Sistemas de Informação'),  -- 2
    ('Engenharia de Produção');  -- 3

INSERT INTO aluno (nome, email, data_ingresso, id_curso) VALUES
    ('Beatriz Moura',   'beatriz.moura@uni.edu',   '2025-02-10', 1),  -- 1
    ('Caio Fernandes',  'caio.fernandes@uni.edu',  '2025-02-10', 2),  -- 2
    ('Daniela Prado',   'daniela.prado@uni.edu',   '2026-02-09', 1),  -- 3
    ('Eduardo Nunes',   'eduardo.nunes@uni.edu',   '2026-02-09', 3);  -- 4

INSERT INTO disciplina (nome, carga_horaria, id_curso) VALUES
    ('Banco de Dados I',        80, 1),  -- 1
    ('Algoritmos',              80, 1),  -- 2
    ('Gestão de Projetos',      60, 2),  -- 3
    ('Pesquisa Operacional',    60, 3);  -- 4

INSERT INTO matricula VALUES
    (1, 1, '2026-1', 8.50),
    (1, 2, '2026-1', 7.00),
    (2, 3, '2026-1', 9.00),
    (3, 1, '2026-2', NULL),
    (4, 4, '2026-2', NULL);


/* =====================================================================
   PROCEDURE sp_aluno
   ---------------------------------------------------------------------
   Parâmetros:
     p_acao           variável de controle (1 a 4, veja o cabeçalho)
     p_id_aluno       aluno alvo (SELECT/UPDATE/DELETE)
     p_nome, p_email, p_data_ingresso, p_id_curso   dados do aluno

   Estrutura: um CASE escolhe a ação e, dentro de cada ramo, IFs
   validam os dados. Quando algo está errado, o SIGNAL interrompe a
   procedure com uma mensagem clara, em vez de deixar o erro genérico
   do banco (ou, pior, não fazer nada em silêncio).
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_aluno;

DELIMITER $$

CREATE PROCEDURE sp_aluno (
    IN p_acao           TINYINT,
    IN p_id_aluno       INT,
    IN p_nome           VARCHAR(100),
    IN p_email          VARCHAR(100),
    IN p_data_ingresso  DATE,
    IN p_id_curso       INT
)
BEGIN
    -- Ações 3 e 4 precisam de um aluno que exista
    IF p_acao IN (3, 4)
       AND NOT EXISTS (SELECT 1 FROM aluno WHERE id_aluno = p_id_aluno) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Aluno não encontrado.';
    END IF;

    CASE p_acao

        -- 1: SELECT -------------------------------------------------------
        WHEN 1 THEN
            SELECT a.id_aluno,
                   a.nome,
                   a.email,
                   a.data_ingresso,
                   c.nome  AS curso
            FROM   aluno a
            JOIN   curso c ON c.id_curso = a.id_curso
            WHERE  p_id_aluno IS NULL OR a.id_aluno = p_id_aluno
            ORDER  BY a.nome;

        -- 2: INSERT -------------------------------------------------------
        WHEN 2 THEN
            IF p_nome IS NULL OR p_email IS NULL OR p_id_curso IS NULL THEN
                SIGNAL SQLSTATE '45000'
                    SET MESSAGE_TEXT = 'Para inserir, informe nome, e-mail e curso.';
            END IF;

            INSERT INTO aluno (nome, email, data_ingresso, id_curso)
            VALUES (p_nome, p_email, COALESCE(p_data_ingresso, CURDATE()), p_id_curso);

            SELECT LAST_INSERT_ID() AS id_aluno_criado,
                   'Aluno inserido.' AS mensagem;

        -- 3: UPDATE -------------------------------------------------------
        WHEN 3 THEN
            -- COALESCE: o campo enviado como NULL mantém o valor atual
            UPDATE aluno
            SET    nome          = COALESCE(p_nome,          nome),
                   email         = COALESCE(p_email,         email),
                   data_ingresso = COALESCE(p_data_ingresso, data_ingresso),
                   id_curso      = COALESCE(p_id_curso,      id_curso)
            WHERE  id_aluno = p_id_aluno;

            SELECT p_id_aluno AS id_aluno, 'Aluno atualizado.' AS mensagem;

        -- 4: DELETE -------------------------------------------------------
        WHEN 4 THEN
            DELETE FROM aluno WHERE id_aluno = p_id_aluno;   -- matrículas saem por CASCADE

            SELECT p_id_aluno AS id_aluno, 'Aluno removido.' AS mensagem;

        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Ação inválida. Use 1 (select), 2 (insert), 3 (update) ou 4 (delete).';
    END CASE;
END $$

DELIMITER ;


/* =====================================================================
   CHAMADAS
   ===================================================================== */

-- 1. Consultar todos os alunos
CALL sp_aluno(1, NULL, NULL, NULL, NULL, NULL);

-- 1. Consultar um aluno
CALL sp_aluno(1, 2, NULL, NULL, NULL, NULL);

-- 2. Inserir (sem data: assume a data de hoje)
CALL sp_aluno(2, NULL, 'Fábio Teixeira', 'fabio.teixeira@uni.edu', NULL, 2);

-- 3. Atualizar só o curso do aluno 3; os demais campos ficam como estão
CALL sp_aluno(3, 3, NULL, NULL, NULL, 2);

-- 4. Remover o aluno 4 (a matrícula dele sai junto)
CALL sp_aluno(4, 4, NULL, NULL, NULL, NULL);

-- Resultado final
CALL sp_aluno(1, NULL, NULL, NULL, NULL, NULL);


/* ---------------------------------------------------------------------
   CHAMADAS QUE DEVEM DAR ERRO (descomente uma por vez)
   --------------------------------------------------------------------- */
-- CALL sp_aluno(9, NULL, NULL, NULL, NULL, NULL);                       -- ação inválida
-- CALL sp_aluno(4, 999, NULL, NULL, NULL, NULL);                        -- aluno não existe
-- CALL sp_aluno(2, NULL, 'Sem Email', NULL, NULL, 1);                   -- faltam dados
-- CALL sp_aluno(2, NULL, 'Repetido', 'beatriz.moura@uni.edu', NULL, 1); -- e-mail duplicado (UNIQUE)
