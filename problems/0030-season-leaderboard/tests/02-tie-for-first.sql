-- name: Tie for first place
-- checks: Two players tie for the top: both are position 1 with a NULL points_behind, and the next player is position 3.
INSERT INTO scores VALUES
    (101, 3011, 2503, 88000, '2025-07-12 20:15:00'),
    (102, 3012, 2503, 72000, '2025-07-13 18:40:21'),
    (103, 3013, 2503, 80250, '2025-07-30 21:02:47'),
    (104, 3012, 2503, 88000, '2025-08-08 19:55:13'),
    (105, 3014, 2503, 64000, '2025-08-19 22:10:36'),
    (106, 3011, 2503, 61000, '2025-09-05 17:28:09');
