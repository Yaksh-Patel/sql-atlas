-- Counts only losses as streak breakers, so a draw or an early exit between two wins is skipped over and the runs join up.
WITH season_results AS (
    SELECT mp.player_id, m.match_id, m.started_at, mp.result
    FROM match_players mp
    JOIN matches m ON m.match_id = mp.match_id
    JOIN seasons s ON s.season_id = 2502
    WHERE m.started_at >= s.starts_at AND m.started_at < s.ends_at
),
keyed AS (
    SELECT player_id, started_at, result,
           SUM(CASE WHEN result = 'loss' THEN 1 ELSE 0 END)
               OVER (PARTITION BY player_id ORDER BY started_at, match_id) AS streak_key
    FROM season_results
),
streaks AS (
    SELECT player_id, streak_key, COUNT(*) AS streak_length,
           MIN(started_at) AS first_match_at, MAX(started_at) AS last_match_at
    FROM keyed
    WHERE result = 'win'
    GROUP BY player_id, streak_key
),
best AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY streak_length DESC, streak_key) AS pick
    FROM streaks
)
SELECT player_id, streak_length, first_match_at, last_match_at
FROM best WHERE pick = 1
ORDER BY streak_length DESC, player_id;
