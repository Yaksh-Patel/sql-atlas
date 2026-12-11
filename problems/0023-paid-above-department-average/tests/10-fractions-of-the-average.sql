-- name: Fractions of the average
-- checks: The comparison is with the exact average: 50000.50 is not above an average of 50000.50 and 50001.00 is; a salary 0.0033 above the average is above it, and shows above_by 0.00.
INSERT INTO departments VALUES
    (10, 'Finance',    'Leeds'),
    (20, 'Legal',      'Leeds'),
    (30, 'Operations', 'Glasgow');
INSERT INTO employees VALUES
    (1, 'Imre Vasko',    10, 50000.00, NULL),
    (2, 'Lotte Brandt',  10, 50000.50, NULL),
    (3, 'Kwame Adjei',   10, 50001.00, NULL),
    (4, 'Sunniva Holm',  20, 40000.00, NULL),
    (5, 'Tobias Reyes',  20, 40000.01, NULL),
    (6, 'Anwen Pryce',   20, 40000.01, NULL),
    (7, 'Polly Eklund',  30, 30000.00, NULL),
    (8, 'Bashir Rahimi', 30, 32000.00, NULL);
