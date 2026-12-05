-- name: A modest department
-- checks: In a low-paid department someone can be above their own average while far below the company's.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (60, 'Operations',  'Glasgow');
INSERT INTO employees VALUES
    (1, 'Celeste Moreau',  10, 120000.00, NULL),
    (2, 'Gideon Fairley',  10, 110000.00, NULL),
    (3, 'Polly Eklund',    60,  31000.00, NULL),
    (4, 'Bashir Rahimi',   60,  34000.00, NULL),
    (5, 'Nell Castell',    60,  29500.00, NULL),
    (6, 'August Wren',     NULL, 140000.00, NULL);
