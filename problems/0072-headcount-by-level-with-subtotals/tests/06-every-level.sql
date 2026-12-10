-- name: Every level, inserted out of order
-- checks: Rows come out by department_id, levels L1 to L6 then the All levels row, Unassigned after the last department and the grand total last, whatever the insert order.
INSERT INTO departments VALUES
    (60, 'Sales',       'Glasgow'),
    (20, 'Operations',  'Leeds'),
    (40, 'Design',      'Remote');
INSERT INTO employees VALUES
    (99, 'Rhys Abernethy',   NULL, 'L2', '2025-09-01', NULL),
    (98, 'Lotte Vermeer',    60,   'L6', '2015-05-18', NULL),
    (97, 'Kwame Asante',     60,   'L5', '2017-02-06', NULL),
    (96, 'Ada Rusk',         60,   'L4', '2019-12-02', NULL),
    (95, 'Pim Talbot',       60,   'L3', '2020-08-10', NULL),
    (94, 'Clem Duarte',      60,   'L2', '2022-10-24', NULL),
    (93, 'Wren Gallagher',   60,   'L1', '2024-07-08', NULL),
    (92, 'Sunniva Berg',     40,   'L3', '2021-04-19', NULL),
    (91, 'Joel Szabo',       40,   'L1', '2025-01-06', NULL),
    (90, 'Nadia Ferreira',   20,   'L5', '2016-11-14', NULL),
    (89, 'Gus Halloran',     20,   'L2', '2023-03-27', NULL),
    (88, 'Yara Pemberton',   20,   'L2', '2022-08-15', NULL),
    (87, 'Dev Moorcroft',    NULL, 'L1', '2025-08-18', NULL);
