-- name: Deleted originals
-- checks: A deleted original doesn't appear, even when reshares beneath it are still up; a live original next to it is counted as usual.
INSERT INTO posts VALUES
    (600401, 4041, NULL,   '2024-08-14 06:45:12', '2024-08-20 09:00:00'),
    (600402, 4042, 600401, '2024-08-14 08:10:35', NULL),
    (600403, 4043, 600402, '2024-08-14 12:37:59', NULL),
    (600404, 4044, NULL,   '2024-08-15 10:05:24', NULL),
    (600405, 4045, 600404, '2024-08-15 11:49:01', NULL),
    (600406, 4046, 600404, '2024-08-15 14:22:47', '2024-08-16 07:15:00'),
    (600407, 4047, NULL,   '2024-08-16 19:58:30', '2024-08-17 22:00:00');
