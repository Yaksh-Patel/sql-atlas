-- name: Nobody above average
-- checks: Every department pays its current staff the same, so nobody qualifies and the result is empty.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Bristol'),
    (20, 'Design',      'Bristol'),
    (30, 'Finance',     'Leeds');
INSERT INTO employees VALUES
    (1, 'Mira Kowal',     20, 52000.00, NULL),
    (2, 'Elliot Jarvis',  20, 52000.00, NULL),
    (3, 'Fen Hesketh',    20, 52000.00, NULL),
    (4, 'Rosa Delgado',   30, 66000.00, NULL),
    (5, 'Ansel Iqbal',    30, 58000.00, '2024-10-31'),
    (6, 'Thea Gorman',    10, 81000.00, NULL),
    (7, 'Lukas Brandt',   10, 81000.00, NULL),
    (8, 'Odile Ferrand',  10, 99000.00, '2022-01-14');
