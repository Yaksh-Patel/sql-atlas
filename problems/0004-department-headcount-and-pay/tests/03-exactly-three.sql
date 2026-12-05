-- name: Exactly three people
-- checks: A department with exactly 3 current staff meets "at least 3" and is kept.
INSERT INTO employees VALUES
    (1, 'Oona Laine',      10, 64000.00, '2021-06-14', NULL),
    (2, 'Rafael Quintero', 10, 70000.00, '2022-10-03', NULL),
    (3, 'Beatrix Hale',    10, 76000.00, '2019-02-18', NULL),
    (4, 'Yusuf Demir',     20, 45000.00, '2023-07-31', NULL),
    (5, 'Clara Mbeki',     20, 47000.00, '2024-04-08', NULL),
    (6, 'Anselm Grau',     20, 49000.00, '2020-12-01', NULL),
    (7, 'Ruby Ashworth',   20, 51000.00, '2018-05-21', NULL),
    (8, 'Ty Nakamura',     30, 98000.00, '2017-08-14', NULL),
    (9, 'Mira Petrova',    30, 99000.00, '2021-01-25', NULL);
