-- name: Self-follows
-- checks: Self-follow rows (one logged twice) are not follows: they add nothing to a count, and a user who follows themself and is followed back by two people they follow is still not their own suggestion.
INSERT INTO follows VALUES
    (4091, 4091, '2023-10-08 01:32:22'),
    (4091, 4091, '2023-10-08 01:32:25'),
    (4092, 4092, '2023-10-09 14:20:15'),
    (4091, 4092, '2024-10-09 12:35:20'),
    (4091, 4093, '2024-10-09 04:15:44'),
    (4092, 4091, '2024-10-10 23:29:02'),
    (4093, 4091, '2024-10-13 12:03:53'),
    (4092, 4094, '2024-10-14 13:50:05'),
    (4093, 4094, '2024-10-14 08:38:55'),
    (4095, 4092, '2024-10-15 18:47:10'),
    (4095, 4093, '2024-10-16 14:02:56'),
    (4095, 4095, '2023-10-16 22:42:03'),
    (4093, 4096, '2024-10-19 06:51:57');
