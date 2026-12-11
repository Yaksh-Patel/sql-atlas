-- name: Two people with the same name
-- checks: Headcount counts people, not names: a department of three where two share a name still has 3.
INSERT INTO employees VALUES
    (1, 'Alex Morgan',   10, 52000.00, '2020-03-02', NULL),
    (2, 'Alex Morgan',   10, 61000.00, '2022-09-12', NULL),
    (3, 'Bryn Castell',  10, 58000.00, '2021-06-21', NULL),
    (4, 'Dara Flynn',    20, 47000.00, '2023-01-16', NULL),
    (5, 'Dara Flynn',    20, 49500.00, '2024-02-05', NULL);
