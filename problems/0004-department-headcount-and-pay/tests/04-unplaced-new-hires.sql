-- name: Unplaced new hires
-- checks: Current staff with no department are not a department, even when there are 3 or more of them.
INSERT INTO employees VALUES
    (1, 'Selma Aho',        NULL, 41000.00, '2025-06-02', NULL),
    (2, 'Dev Kapoor',       NULL, 43500.00, '2025-06-02', NULL),
    (3, 'Lucia Ortega',     NULL, 39000.00, '2025-06-09', NULL),
    (4, 'Finn Gallagher',   NULL, 45000.00, '2025-06-16', NULL),
    (5, 'Imogen Tate',      30,   72000.00, '2019-03-11', NULL),
    (6, 'Kwame Asante',     30,   68000.00, '2020-07-06', NULL),
    (7, 'Vera Novak',       30,   75500.00, '2022-09-19', NULL),
    (8, 'Odile Marchand',   NULL, 52000.00, '2024-11-04', '2025-01-10');
