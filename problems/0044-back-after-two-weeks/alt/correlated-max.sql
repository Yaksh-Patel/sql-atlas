-- No window function: for each play day, a correlated subquery finds the player's latest earlier play day with MAX.
WITH play_days AS (
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
),
gaps AS (
    SELECT d.player_id, d.play_day,
           (SELECT MAX(e.play_day)
            FROM play_days e
            WHERE e.player_id = d.player_id
              AND e.play_day < d.play_day) AS last_played_on
    FROM play_days d
    WHERE d.play_day >= DATE '2024-01-01' AND d.play_day < DATE '2025-01-01'
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
ORDER BY returned_on, player_id;
