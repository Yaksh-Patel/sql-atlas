-- name: Sort order
-- checks: Pairs are sorted by user_a then user_b, though the rows were inserted in the opposite order and the higher id often followed first.
INSERT INTO follows VALUES
    (4070, 4061, '2025-03-01 09:00:00'),
    (4069, 4061, '2025-03-02 10:18:26'),
    (4068, 4063, '2025-03-03 11:37:52'),
    (4063, 4062, '2025-03-04 12:56:19'),
    (4063, 4068, '2025-03-05 14:15:43'),
    (4062, 4063, '2025-03-06 15:34:08'),
    (4061, 4069, '2025-03-07 16:52:35'),
    (4061, 4070, '2025-03-08 18:11:01');
