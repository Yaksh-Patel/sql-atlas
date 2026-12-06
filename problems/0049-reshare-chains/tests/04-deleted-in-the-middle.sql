-- name: A deleted reshare in the middle
-- checks: Reshares beneath a deleted reshare are hidden even though they are still up, so they add nothing to the total or the chain; a deleted reshare at the bottom of a branch shortens it.
INSERT INTO posts VALUES
    (600301, 4031, NULL,   '2024-07-08 08:00:00', NULL),
    (600302, 4032, 600301, '2024-07-08 09:12:27', NULL),
    (600303, 4033, 600302, '2024-07-08 10:31:40', '2024-07-10 12:00:00'),
    (600304, 4034, 600303, '2024-07-08 13:55:03', NULL),
    (600305, 4035, 600304, '2024-07-09 07:18:16', NULL),
    (600306, 4036, 600301, '2024-07-09 08:40:58', NULL),
    (600307, 4037, 600306, '2024-07-09 11:02:33', '2024-07-09 11:30:00'),
    (600308, 4038, 600302, '2024-07-09 15:26:49', NULL);
