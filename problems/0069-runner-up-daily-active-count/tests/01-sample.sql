-- name: Sample
-- checks: The example from the statement: two days share the top count, today's count isn't in yet (NULL), and the runner-up is the next count below the top.
INSERT INTO daily_actives VALUES
    ('2025-02-01', 4815),
    ('2025-02-02', 4390),
    ('2025-02-03', 5512),
    ('2025-02-04', 5640),
    ('2025-02-05', 5812),
    ('2025-02-06', 5377),
    ('2025-02-07', 4968),
    ('2025-02-08', 4207),
    ('2025-02-09', 4423),
    ('2025-02-10', 5812),
    ('2025-02-11', 5598),
    ('2025-02-12', NULL);
