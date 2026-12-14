CREATE DATABASE IF NOT EXISTS universidade_procedures CHARACTER SET utf8mb4;
USE universidade_procedures;

CREATE TABLE IF NOT EXISTS aluno (
    aluno_id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(120) NOT NULL CHECK (CHAR_LENGTH(TRIM(nome)) > 0),
    email VARCHAR(254) NOT NULL UNIQUE,
    curso VARCHAR(100) NOT NULL CHECK (CHAR_LENGTH(TRIM(curso)) > 0),
    CHECK (CHAR_LENGTH(TRIM(email)) > 0)
) ENGINE = InnoDB;

DROP PROCEDURE IF EXISTS gerenciar_aluno;

DELIMITER $$
CREATE PROCEDURE gerenciar_aluno(
    IN p_opcao INT,
    IN p_aluno_id INT UNSIGNED,
    IN p_nome VARCHAR(120),
    IN p_email VARCHAR(254),
    IN p_curso VARCHAR(100)
)
SQL SECURITY INVOKER
BEGIN
    IF p_aluno_id IS NULL OR p_aluno_id = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe um ID de aluno positivo.';
    END IF;

    CASE p_opcao
        WHEN 1 THEN
            SELECT aluno_id, nome, email, curso FROM aluno WHERE aluno_id = p_aluno_id;
        WHEN 2 THEN
            UPDATE aluno SET nome = p_nome, email = p_email, curso = p_curso
            WHERE aluno_id = p_aluno_id;
            SELECT ROW_COUNT() AS linhas_alteradas;
        WHEN 3 THEN
            DELETE FROM aluno WHERE aluno_id = p_aluno_id;
            SELECT ROW_COUNT() AS linhas_removidas;
        WHEN 4 THEN
            INSERT INTO aluno (aluno_id, nome, email, curso)
            VALUES (p_aluno_id, p_nome, p_email, p_curso);
            SELECT ROW_COUNT() AS linhas_inseridas;
        ELSE
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opção inválida. Use 1, 2, 3 ou 4.';
    END CASE;
END$$
DELIMITER ;

-- Demonstração transacional. O ROLLBACK mantém os dados de teste fora do banco.
START TRANSACTION;
CALL gerenciar_aluno(4, 9001, 'Ana Ribeiro', 'ana.teste@example.com', 'Sistemas de Informação');
CALL gerenciar_aluno(1, 9001, NULL, NULL, NULL);
CALL gerenciar_aluno(2, 9001, 'Ana Ribeiro', 'ana.teste@example.com', 'Engenharia de Software');
CALL gerenciar_aluno(1, 9001, NULL, NULL, NULL);
CALL gerenciar_aluno(3, 9001, NULL, NULL, NULL);
CALL gerenciar_aluno(1, 9001, NULL, NULL, NULL);
ROLLBACK;
