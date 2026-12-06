-- Two ROW_NUMBERs, but the per-result one is partitioned by result only, so every player's wins are numbered together.
WITH season_results AS (
    SELECT mp.player_id, m.match_id, m.started_at, mp.result
    FROM match_players mp
    JOIN matches m ON m.match_id = mp.match_id
    JOIN seasons s ON s.season_id = 2502
    WHERE m.started_at >= s.starts_at AND m.started_at < s.ends_at
),
numbered AS (
    SELECT player_id, started_at, result,
           ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY started_at, match_id)
         - ROW_NUMBER() OVER (PARTITION BY result ORDER BY started_at, match_id) AS grp
    FROM season_results
),
streaks AS (
    SELECT player_id, COUNT(*) AS streak_length,
           MIN(started_at) AS first_match_at, MAX(started_at) AS last_match_at
    FROM numbered
    WHERE result = 'win'
    GROUP BY player_id, grp
),
best AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY streak_length DESC, first_match_at) AS pick
    FROM streaks
)
SELECT player_id, streak_length, first_match_at, last_match_at
FROM best WHERE pick = 1
ORDER BY streak_length DESC, player_id;
