-- Tworzenie i wypełnianie tabeli A
CREATE TABLE table_a (
    dimension_1 VARCHAR(10),
    dimension_2 VARCHAR(10),
    dimension_3 VARCHAR(10),
    measure_1 INT
);

INSERT INTO table_a (dimension_1, dimension_2, dimension_3, measure_1) VALUES
('a', 'I', 'K', 1),
('a', 'J', 'L', 7),
('b', 'I', 'M', 2),
('c', 'J', 'N', 5);

-- Tworzenie i wypełnianie tabeli B
CREATE TABLE table_b (
    dimension_1 VARCHAR(10),
    dimension_2 VARCHAR(10),
    measure_2 INT
);

INSERT INTO table_b (dimension_1, dimension_2, measure_2) VALUES
('a', 'J', 7),
('b', 'J', 10),
('d', 'J', 4);

-- Tworzenie i wypełnianie tabeli MAP
CREATE TABLE table_map (
    dimension_1 VARCHAR(10),
    correct_dimension_2 VARCHAR(10)
);

INSERT INTO table_map (dimension_1, correct_dimension_2) VALUES
('a', 'W'),
('a', 'W'),
('b', 'X'),
('c', 'Y'),
('b', 'X'),
('d', 'Z');




WITH map_unique AS (
    SELECT DISTINCT
        dimension_1,
        correct_dimension_2
    FROM
        table_map
),

data_from_a AS (
    SELECT
        a.dimension_1,
        mu.correct_dimension_2 AS dimension_2,
        COALESCE(a.measure_1, 0) AS measure_1,
        0 AS measure_2
    FROM
        table_a AS a
    JOIN
        map_unique AS mu ON a.dimension_1 = mu.dimension_1
),

data_from_b AS (
    SELECT
        b.dimension_1,
        mu.correct_dimension_2 AS dimension_2,
        0 AS measure_1,
        COALESCE(b.measure_2, 0) AS measure_2
    FROM
        table_b AS b
    JOIN
        map_unique AS mu ON b.dimension_1 = mu.dimension_1
),

combined_data AS (
    SELECT * FROM data_from_a
    UNION ALL
    SELECT * FROM data_from_b
)

SELECT
    dimension_1,
    dimension_2,
    SUM(measure_1) AS measure_1,
    SUM(measure_2) AS measure_2
FROM
    combined_data
GROUP BY
    dimension_1,
    dimension_2
ORDER BY
    dimension_1,
    dimension_2;