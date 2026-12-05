-- name: Averages that need rounding
-- checks: The average is rounded with ROUND(…, 2): 50000.005 becomes 50000.01, and 66666.666… becomes 66666.67.
INSERT INTO employees VALUES
    (1, 'Agnes Moreau',    10, 50000.00, '2020-01-13', NULL),
    (2, 'Bilal Rahman',    10, 50000.00, '2021-04-19', NULL),
    (3, 'Cora Lindgren',   10, 50000.01, '2019-10-28', NULL),
    (4, 'Dmitri Volkov',   10, 50000.01, '2022-07-04', NULL),
    (5, 'Esme Thornton',   20, 60000.00, '2018-09-03', NULL),
    (6, 'Faisal Nouri',    20, 70000.00, '2023-05-22', NULL),
    (7, 'Gwen Pryce',      20, 70000.00, '2016-12-12', NULL),
    (8, 'Hamish Laird',    20, 95000.00, '2015-08-17', '2021-03-31');
