-- name: Self-follows
-- checks: Users who follow themselves (once or twice) are not a mutual pair with themselves; their real mutual follows still count.
INSERT INTO follows VALUES
    (4021, 4021, '2023-05-02 10:30:00'),
    (4021, 4021, '2023-05-02 10:30:01'),
    (4022, 4022, '2023-05-09 08:14:37'),
    (4021, 4023, '2024-02-14 19:20:48'),
    (4023, 4021, '2024-02-15 07:05:12'),
    (4022, 4023, '2024-03-21 22:38:26');
