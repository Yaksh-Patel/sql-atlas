-- name: Runs from other seasons
-- checks: Big scores from seasons 2501, 2502 and 2504 don't count, and players who only played in other seasons are not on the leaderboard.
INSERT INTO scores VALUES
    (401, 3041, 2502, 99000, '2025-05-03 20:00:00'),
    (402, 3041, 2503, 60000, '2025-07-19 19:22:13'),
    (403, 3042, 2503, 65000, '2025-08-05 21:37:48'),
    (404, 3043, 2504, 120000, '2025-10-11 18:04:59'),
    (405, 3044, 2501, 10000, '2025-02-14 17:45:30'),
    (406, 3045, 2503, 30000, '2025-09-29 23:58:41'),
    (407, 3045, 2504, 70000, '2025-10-01 00:02:17');
