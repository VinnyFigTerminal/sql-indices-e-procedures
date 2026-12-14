CREATE DATABASE IF NOT EXISTS ecommerce_procedures CHARACTER SET utf8mb4;
USE ecommerce_procedures;

CREATE TABLE IF NOT EXISTS produto (
    produto_id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(120) NOT NULL CHECK (CHAR_LENGTH(TRIM(nome)) > 0),
    preco DECIMAL(10, 2) NOT NULL CHECK (preco >= 0),
    estoque INT NOT NULL CHECK (estoque >= 0)
) ENGINE = InnoDB;

DROP PROCEDURE IF EXISTS gerenciar_produto;

DELIMITER $$
CREATE PROCEDURE gerenciar_produto(
    IN p_opcao INT,
    IN p_produto_id INT UNSIGNED,
    IN p_nome VARCHAR(120),
    IN p_preco DECIMAL(10, 2),
    IN p_estoque INT
)
SQL SECURITY INVOKER
BEGIN
    IF p_produto_id IS NULL OR p_produto_id = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe um ID de produto positivo.';
    END IF;

    CASE p_opcao
        WHEN 1 THEN
            SELECT produto_id, nome, preco, estoque FROM produto WHERE produto_id = p_produto_id;
        WHEN 2 THEN
            UPDATE produto SET nome = p_nome, preco = p_preco, estoque = p_estoque
            WHERE produto_id = p_produto_id;
            SELECT ROW_COUNT() AS linhas_alteradas;
        WHEN 3 THEN
            DELETE FROM produto WHERE produto_id = p_produto_id;
            SELECT ROW_COUNT() AS linhas_removidas;
        WHEN 4 THEN
            INSERT INTO produto (produto_id, nome, preco, estoque)
            VALUES (p_produto_id, p_nome, p_preco, p_estoque);
            SELECT ROW_COUNT() AS linhas_inseridas;
        ELSE
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opção inválida. Use 1, 2, 3 ou 4.';
    END CASE;
END$$
DELIMITER ;

-- Demonstração transacional. O ROLLBACK mantém os dados de teste fora do banco.
START TRANSACTION;
CALL gerenciar_produto(4, 9001, 'Teclado', 129.90, 15);
CALL gerenciar_produto(1, 9001, NULL, NULL, NULL);
CALL gerenciar_produto(2, 9001, 'Teclado', 119.90, 20);
CALL gerenciar_produto(1, 9001, NULL, NULL, NULL);
CALL gerenciar_produto(3, 9001, NULL, NULL, NULL);
CALL gerenciar_produto(1, 9001, NULL, NULL, NULL);
ROLLBACK;
