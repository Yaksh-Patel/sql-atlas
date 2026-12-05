-- name: Quiet months
-- checks: Plays only in February and May: the other four months must still appear, with 0 in every column.
INSERT INTO plays VALUES
    (90, 1, 'mobile', '2025-02-10 07:30:00'),
    (91, 2, 'tv',     '2025-02-10 20:00:00'),
    (92, 1, 'mobile', '2025-02-11 07:35:00'),
    (93, 3, 'web',    '2025-05-02 14:00:00'),
    (94, 3, 'tablet', '2025-05-02 21:00:00'),
    (95, 2, 'tv',     '2025-05-20 20:30:00'),
    (96, 4, 'tv',     '2025-08-14 19:00:00');
