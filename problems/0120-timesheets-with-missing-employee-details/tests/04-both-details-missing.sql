-- name: Both details missing
-- checks: Every mix of NULL, empty and spaces in both details at once: still an incomplete record, and one row per timesheet.
INSERT INTO employees VALUES
    (41, 'Starter A', NULL, NULL),
    (42, 'Starter B', NULL, ''),
    (43, 'Starter C', NULL, '    '),
    (44, 'Starter D', '', NULL),
    (45, 'Starter E', '', ''),
    (46, 'Starter F', '', '    '),
    (47, 'Starter G', '    ', NULL),
    (48, 'Starter H', '    ', ''),
    (49, 'Starter I', '    ', '    '),
    (50, 'Jonas Weber', 'Planner', 'CC-300');

INSERT INTO timesheets VALUES
    (3301, 41, '2025-07-07', 37.5),
    (3302, 42, '2025-07-07', 37.5),
    (3303, 43, '2025-07-07', 37.5),
    (3304, 44, '2025-07-07', 37.5),
    (3305, 45, '2025-07-07', 37.5),
    (3306, 46, '2025-07-07', 37.5),
    (3307, 47, '2025-07-07', 37.5),
    (3308, 48, '2025-07-07', 37.5),
    (3309, 49, '2025-07-07', 37.5),
    (3310, 50, '2025-07-07', 37.5);
