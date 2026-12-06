-- Flag each win that follows a non-win (or opens the season) with LAG, number the streaks with a running sum of the flags, then rank them.
WITH season_results AS (
    SELECT mp.player_id, m.match_id, m.started_at, mp.result
    FROM match_players mp
    JOIN matches m ON m.match_id = mp.match_id
    JOIN seasons s ON s.season_id = 2502
    WHERE m.started_at >= s.starts_at AND m.started_at < s.ends_at
),
flagged AS (
    SELECT player_id, match_id, started_at, result,
           CASE WHEN result = 'win'
                 AND LAG(result) OVER (PARTITION BY player_id ORDER BY started_at, match_id) IS DISTINCT FROM 'win'
                THEN 1 ELSE 0 END AS starts_streak
    FROM season_results
),
numbered AS (
    SELECT player_id, started_at, result,
           SUM(starts_streak) OVER (PARTITION BY player_id ORDER BY started_at, match_id) AS streak_no
    FROM flagged
),
streaks AS (
    SELECT player_id, streak_no, COUNT(*) AS streak_length,
           MIN(started_at) AS first_match_at, MAX(started_at) AS last_match_at
    FROM numbered
    WHERE result = 'win'
    GROUP BY player_id, streak_no
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY player_id ORDER BY streak_length DESC, streak_no) AS r
    FROM streaks
)
SELECT player_id, streak_length, first_match_at, last_match_at
FROM ranked
WHERE r = 1
ORDER BY streak_length DESC, player_id;
