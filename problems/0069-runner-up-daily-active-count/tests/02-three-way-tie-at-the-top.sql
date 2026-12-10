-- name: Three days tied for the top
-- checks: The top count happens on three days; the runner-up is the next distinct count, not the top count again, and RANK numbering skips 2 here.
INSERT INTO daily_actives VALUES
    ('2025-03-01', 6120),
    ('2025-03-02', 6475),
    ('2025-03-03', 6475),
    ('2025-03-04', 5983),
    ('2025-03-05', 6475),
    ('2025-03-06', 6302),
    ('2025-03-07', 6302),
    ('2025-03-08', 5741);
