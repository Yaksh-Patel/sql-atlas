-- name: Paid exactly the average
-- checks: A one-person department, a two-way tie and someone paid exactly the average: being equal to the average is not above it.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Remote'),
    (20, 'Design',      'Leeds'),
    (30, 'Finance',     'Glasgow'),
    (50, 'Operations',  'Leeds');
INSERT INTO employees VALUES
    (1, 'Orla Brannigan',  30,  83000.00, NULL),
    (2, 'Kasper Lind',     20,  57000.00, NULL),
    (3, 'Zainab Adeyemi',  20,  57000.00, NULL),
    (4, 'Hamish Gorrie',   50,  39500.00, NULL),
    (5, 'Esme Whitlock',   50,  45500.00, NULL),
    (6, 'Viktor Hale',     50,  42500.00, NULL),
    (7, 'Leona Marsh',     10,  99000.00, NULL),
    (8, 'Arjun Pillai',    10, 105000.00, '2023-06-30');
