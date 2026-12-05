-- name: Leavers tip the count
-- checks: A department of 2 current staff and 3 leavers is too small; leavers' salaries stay out of the average.
INSERT INTO employees VALUES
    (1,  'Priya Rao',        50,  54000.00, '2020-01-06', NULL),
    (2,  'Declan Moss',      50,  57500.00, '2021-03-22', NULL),
    (3,  'Ingrid Sato',      50,  61000.00, '2016-09-05', '2022-04-30'),
    (4,  'Marcus Webb',      50,  59000.00, '2018-02-12', '2023-10-13'),
    (5,  'Zara Okafor',      50,  52500.00, '2019-11-25', '2025-03-07'),
    (6,  'Elio Ferrante',    60,  88000.00, '2017-05-15', NULL),
    (7,  'Hana Kowalski',    60,  93000.00, '2020-08-24', NULL),
    (8,  'Bram de Wit',      60,  79000.00, '2023-01-09', NULL),
    (9,  'Saoirse Byrne',    60, 180000.00, '2015-04-13', '2024-12-20'),
    (10, 'Tariq Siddiqui',   60, 210000.00, '2015-01-05', '2025-02-28');
