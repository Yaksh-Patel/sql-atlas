-- name: Sample
-- checks: The example from the statement: leavers, an unplaced new hire, someone paid exactly the average, and two Engineering departments.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (20, 'Design',      'Bristol'),
    (30, 'Finance',     'Leeds'),
    (40, 'Engineering', 'Glasgow');
INSERT INTO employees VALUES
    (1,  'Maren Holt',        10,  72000.00, NULL),
    (2,  'Tobias Achterberg', 10,  64500.00, NULL),
    (3,  'Ifeoma Clarke',     10,  88000.50, NULL),
    (4,  'Ellen Strand',      10, 120000.00, '2024-03-29'),
    (5,  'Callum Reid',       20,  51000.00, NULL),
    (6,  'Noor Haddad',       20,  47250.00, NULL),
    (7,  'Felix Barros',      20,  55800.00, NULL),
    (8,  'Greta Lindqvist',   20,  49000.00, '2023-11-17'),
    (9,  'Amara Osei',        30,  61000.00, NULL),
    (10, 'Jonah Pike',        30,  58500.00, NULL),
    (11, 'Sadie Mercer',      30,  60250.00, NULL),
    (12, 'Kofi Annand',       40,  69000.00, NULL),
    (13, 'Lena Vasquez',      40,  81500.00, NULL),
    (14, 'Ravi Menon',        40,  75250.00, NULL),
    (15, 'Hugo Fairbairn',    NULL, 47000.00, NULL);
