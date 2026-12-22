-- name: Two dates in one week
-- checks: Patients seen on two or three dates of the same week: first then regular, return then regular, and regular twice. Each date counts.
INSERT INTO appointments VALUES
    (6625, 1701, 100, 'completed', '2025-02-03 09:00:00'),
    (6622, 1701, 100, 'completed', '2025-02-06 09:00:00'),
    (6631, 1701, 100, 'completed', '2025-02-07 09:00:00'),
    (6613, 1702, 101, 'completed', '2024-03-12 09:00:00'),
    (6601, 1702, 101, 'completed', '2025-02-04 09:00:00'),
    (6628, 1702, 101, 'completed', '2025-02-05 09:00:00'),
    (6604, 1703, 102, 'completed', '2025-01-30 09:00:00'),
    (6607, 1703, 102, 'completed', '2025-02-04 09:00:00'),
    (6619, 1703, 102, 'completed', '2025-02-08 09:00:00'),
    (6616, 1704, 103, 'completed', '2025-02-09 09:00:00'),
    (6610, 1704, 103, 'completed', '2025-02-10 09:00:00');
