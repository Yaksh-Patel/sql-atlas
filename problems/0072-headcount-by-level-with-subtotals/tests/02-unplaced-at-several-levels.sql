-- name: New hires at several levels
-- checks: Four unplaced new hires at three levels form their own Unassigned block with its own All levels row, kept apart from the grand total; the grand total includes them.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Bristol'),
    (20, 'Sales',       'Remote');
INSERT INTO employees VALUES
    (21, 'Petra Novak',      10,   'L3', '2018-05-14', NULL),
    (22, 'Dmitri Albescu',   10,   'L4', '2016-02-01', NULL),
    (23, 'Saoirse Kane',     10,   'L3', '2022-03-07', NULL),
    (24, 'Oluwaseun Bright', 20,   'L2', '2023-08-21', NULL),
    (25, 'Wen Li',           20,   'L2', '2024-04-15', NULL),
    (26, 'Arlo Penrose',     NULL, 'L1', '2025-07-01', NULL),
    (27, 'Bea Lacroix',      NULL, 'L1', '2025-07-01', NULL),
    (28, 'Tariq Haldane',    NULL, 'L3', '2025-06-23', NULL),
    (29, 'Jun Moreau',       NULL, 'L5', '2025-05-12', NULL),
    (30, 'Elsie Varga',      20,   'L4', '2017-09-04', '2023-06-30');
