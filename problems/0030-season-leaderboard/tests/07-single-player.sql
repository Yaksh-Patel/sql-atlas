-- name: Only one player this season
-- checks: A leaderboard of one: position 1, NULL points_behind, and the player's best run (not the last), with a player from season 2504 left out.
INSERT INTO scores VALUES
    (601, 3061, 2503, 33000, '2025-07-20 19:05:00'),
    (602, 3061, 2503, 58750, '2025-08-02 20:30:41'),
    (603, 3061, 2503, 41200, '2025-09-14 21:16:27'),
    (604, 3061, 2503, 39900, '2025-09-30 23:59:59'),
    (605, 3062, 2504, 72000, '2025-10-03 18:44:12');
