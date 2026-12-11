-- name: Averages that end in half a penny
-- checks: The comparison and above_by use the exact average: 38,000.01 is above an average of 38,000.005 (shown as 38,000.01), and above_by is rounded after subtracting (999.995 gives 1000.00, not 999.99).
INSERT INTO departments VALUES
    (10, 'Finance', 'Leeds'),
    (20, 'Legal',   'Leeds');
INSERT INTO employees VALUES
    (1, 'Imre Vasko',     10, 40000.00, NULL),
    (2, 'Lotte Brandt',   10, 42000.00, NULL),
    (3, 'Kwame Adjei',    10, 44000.00, NULL),
    (4, 'Sunniva Holm',   10, 46000.02, NULL),
    (5, 'Tobias Reyes',   20, 38000.00, NULL),
    (6, 'Anwen Pryce',    20, 38000.01, NULL);
