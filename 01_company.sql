CREATE DATABASE IF NOT EXISTS company_indices CHARACTER SET utf8mb4;
USE company_indices;

CREATE TABLE IF NOT EXISTS department (
    department_id INT UNSIGNED PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS employee (
    employee_id INT UNSIGNED PRIMARY KEY,
    department_id INT UNSIGNED NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    -- Agrupa empregados por departamento e permite percorrer os nomes no índice.
    INDEX idx_employee_department_name USING BTREE (department_id, full_name),
    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id) REFERENCES department (department_id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS department_location (
    department_id INT UNSIGNED NOT NULL,
    city VARCHAR(100) NOT NULL,
    PRIMARY KEY (department_id, city),
    -- O índice secundário do InnoDB também contém a PK, incluindo department_id.
    INDEX idx_department_location_city USING BTREE (city),
    CONSTRAINT fk_location_department
        FOREIGN KEY (department_id) REFERENCES department (department_id)
) ENGINE = InnoDB;

INSERT INTO department (department_id, department_name) VALUES
    (1, 'Engenharia'),
    (2, 'Finanças'),
    (3, 'Pessoas'),
    (4, 'Pesquisa')
ON DUPLICATE KEY UPDATE department_id = department.department_id;

INSERT INTO department_location (department_id, city) VALUES
    (1, 'São Paulo'),
    (1, 'Curitiba'),
    (2, 'São Paulo'),
    (3, 'Recife'),
    (4, 'Curitiba')
ON DUPLICATE KEY UPDATE department_id = department_location.department_id;

INSERT INTO employee (employee_id, department_id, full_name) VALUES
    (101, 1, 'Ana Alves'),
    (102, 1, 'Carlos Nunes'),
    (103, 1, 'Luana Santos'),
    (104, 2, 'Bruno Costa'),
    (105, 2, 'Isabela Lima'),
    (106, 3, 'Maria Rocha')
ON DUPLICATE KEY UPDATE employee_id = employee.employee_id;

-- 1. Departamento com mais pessoas. Retorna todos em caso de empate.
WITH department_totals AS (
    SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS total_people
    FROM department AS d
    LEFT JOIN employee AS e ON e.department_id = d.department_id
    GROUP BY d.department_id, d.department_name
),
ranked_departments AS (
    SELECT department_id, department_name, total_people,
           DENSE_RANK() OVER (ORDER BY total_people DESC) AS position_by_size
    FROM department_totals
)
SELECT department_id, department_name, total_people
FROM ranked_departments
WHERE position_by_size = 1
ORDER BY department_id;

-- 2. Departamentos por cidade. Uma linha para cada unidade de um departamento.
SELECT l.city, d.department_id, d.department_name
FROM department_location AS l
JOIN department AS d ON d.department_id = l.department_id
ORDER BY l.city, l.department_id;

-- 3. Relação de empregados por departamento.
SELECT d.department_id, d.department_name, e.employee_id, e.full_name
FROM department AS d
JOIN employee AS e ON e.department_id = d.department_id
ORDER BY d.department_id, e.full_name, e.employee_id;
