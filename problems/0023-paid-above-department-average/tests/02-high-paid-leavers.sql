-- name: High-paid leavers
-- checks: Leavers on high salaries must not raise their old department's average, and must not be returned themselves.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (20, 'People',      'Remote');
INSERT INTO employees VALUES
    (1, 'Priya Lund',      10,  70000.00, NULL),
    (2, 'Oskar Brennan',   10,  76000.00, NULL),
    (3, 'Della Frost',     10,  64000.00, NULL),
    (4, 'Marcus Ilunga',   10, 150000.00, '2025-02-28'),
    (5, 'Hana Sato',       20,  46000.00, NULL),
    (6, 'Rhys Tamberlane', 20,  52500.00, NULL),
    (7, 'Beatriz Coelho',  20,  61000.00, '2022-07-15');
