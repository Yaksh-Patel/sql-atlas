-- name: Order and year end
-- checks: Rows are stored newest first and the larger id usually writes first; the answer is still keyed by the smaller id and ordered by user_a, user_b, started_at. A conversation over midnight on New Year's Eve stays whole.
INSERT INTO direct_messages VALUES
    (1106012, 4609, 4601, '2025-01-01 10:00:00'),
    (1106011, 4601, 4609, '2025-01-01 00:20:00'),
    (1106010, 4609, 4601, '2024-12-31 23:40:00'),
    (1106009, 4605, 4601, '2024-12-31 23:55:00'),
    (1106008, 4601, 4605, '2024-12-30 09:00:00'),
    (1106007, 4605, 4601, '2024-12-30 08:30:00'),
    (1106006, 4605, 4609, '2024-12-29 19:00:00'),
    (1106005, 4609, 4605, '2024-12-29 18:00:00'),
    (1106004, 4601, 4605, '2024-12-28 12:00:00'),
    (1106003, 4605, 4601, '2024-12-28 11:01:00'),
    (1106002, 4609, 4601, '2024-12-27 16:00:00'),
    (1106001, 4601, 4609, '2024-12-20 08:00:00');
