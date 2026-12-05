-- name: No mutual follows
-- checks: A follow cycle (A follows B, B follows C, C follows A) has no pair that follows each other, so the result is empty.
INSERT INTO follows VALUES
    (4031, 4032, '2024-08-01 12:00:00'),
    (4032, 4033, '2024-08-02 13:15:41'),
    (4033, 4031, '2024-08-03 18:29:07'),
    (4034, 4031, '2024-08-05 21:46:53'),
    (4032, 4035, '2024-08-09 06:58:30');
