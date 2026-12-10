-- name: Top seeds withdrawn
-- checks: When seeds 1 and 2 pull out, seed 3 is now the best remaining entrant and plays in match 1.
INSERT INTO tournament_entries VALUES
    (401, 3301, 1, '2025-08-01 12:00:00'),
    (401, 3302, 2, '2025-08-01 12:05:00'),
    (401, 3303, 3, NULL),
    (401, 3304, 4, NULL),
    (401, 3305, 5, NULL),
    (401, 3306, 6, NULL),
    (401, 3307, 7, NULL),
    (401, 3308, 8, NULL);
