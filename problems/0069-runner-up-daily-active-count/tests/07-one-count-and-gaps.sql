-- name: One count among missing days
-- checks: Two days share the only count and the other days are NULL: there is still no second distinct count, so the answer is one row with NULL.
INSERT INTO daily_actives VALUES
    ('2025-07-01', 5150),
    ('2025-07-02', NULL),
    ('2025-07-03', 5150),
    ('2025-07-04', NULL);
