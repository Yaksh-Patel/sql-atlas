-- name: Two departments with the same name
-- checks: Engineering in Leeds and Engineering in Bristol are separate departments with very different averages; nobody may appear twice.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (20, 'Design',      'Leeds'),
    (40, 'Engineering', 'Bristol');
INSERT INTO employees VALUES
    (1, 'Anouk Verhoeven', 10, 98000.00, NULL),
    (2, 'Dylan Price',     10, 91000.00, NULL),
    (3, 'Mei Tanaka',      10, 96000.00, NULL),
    (4, 'Rafael Quintero', 40, 62000.00, NULL),
    (5, 'Freya Halloran',  40, 57500.00, NULL),
    (6, 'Samuel Okafor',   40, 60500.00, NULL),
    (7, 'Ingrid Solberg',  20, 50000.00, NULL),
    (8, 'Tariq Hussain',   20, 54000.00, NULL);
