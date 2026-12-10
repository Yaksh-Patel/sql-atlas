-- name: Days not counted yet
-- checks: Several days have no count yet (NULL); they are left out, so NULL is neither the top count nor the runner-up and does not push the top count into second place.
INSERT INTO daily_actives VALUES
    ('2025-06-10', NULL),
    ('2025-06-11', 7015),
    ('2025-06-12', 7260),
    ('2025-06-13', NULL),
    ('2025-06-14', 6890),
    ('2025-06-15', 7188),
    ('2025-06-16', NULL);
