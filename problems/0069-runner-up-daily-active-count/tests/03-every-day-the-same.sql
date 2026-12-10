-- name: Every day the same
-- checks: Four days with the same count have no runner-up: the answer is one row with NULL, not the top count and not an empty result.
INSERT INTO daily_actives VALUES
    ('2025-04-07', 3804),
    ('2025-04-08', 3804),
    ('2025-04-09', 3804),
    ('2025-04-10', 3804);
