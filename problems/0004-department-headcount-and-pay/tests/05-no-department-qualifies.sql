-- name: No department qualifies
-- checks: When every department has fewer than 3 current staff, the answer is empty.
INSERT INTO employees VALUES
    (1, 'Astrid Berg',     10, 83000.00, '2018-04-23', NULL),
    (2, 'Leon Fischer',    10, 87000.00, '2020-06-29', NULL),
    (3, 'Nia Roberts',     10, 91000.00, '2016-03-07', '2024-09-30'),
    (4, 'Paolo Ricci',     20, 58000.00, '2021-11-15', NULL),
    (5, 'Hester Doyle',    20, 60500.00, '2017-01-30', '2023-06-30'),
    (6, 'Samir Haddad',    20, 62000.00, '2019-08-12', '2025-04-25'),
    (7, 'Wren Callow',     40, 99000.00, '2022-02-14', NULL);
