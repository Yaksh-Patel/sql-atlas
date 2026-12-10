-- name: Sample
-- checks: The example from the statement: three departments with current staff, a department whose only member has left, two leavers, and two new hires not yet placed in a department.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (20, 'Design',      'Bristol'),
    (30, 'Finance',     'Leeds'),
    (40, 'People',      'Glasgow');
INSERT INTO employees VALUES
    (1,  'Maren Holt',        10,   'L2', '2021-09-13', NULL),
    (2,  'Tobias Achterberg', 10,   'L3', '2019-04-01', NULL),
    (3,  'Ifeoma Clarke',     10,   'L3', '2020-02-17', NULL),
    (4,  'Ravi Menon',        10,   'L5', '2016-06-06', NULL),
    (5,  'Ellen Strand',      10,   'L2', '2022-01-10', '2024-08-31'),
    (6,  'Callum Reid',       20,   'L1', '2024-09-02', NULL),
    (7,  'Noor Haddad',       20,   'L3', '2018-11-05', NULL),
    (8,  'Felix Barros',      20,   'L1', '2025-01-13', NULL),
    (9,  'Amara Osei',        30,   'L4', '2017-03-20', NULL),
    (10, 'Jonah Pike',        30,   'L4', '2019-07-29', '2025-02-28'),
    (11, 'Sadie Mercer',      40,   'L3', '2020-10-12', '2024-12-20'),
    (12, 'Hugo Fairbairn',    NULL, 'L1', '2025-06-02', NULL),
    (13, 'Lena Vasquez',      NULL, 'L2', '2025-06-16', NULL),
    (14, 'Kofi Annand',       30,   'L2', '2023-05-08', NULL);
