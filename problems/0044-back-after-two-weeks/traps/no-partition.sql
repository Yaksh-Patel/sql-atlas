-- LAG without PARTITION BY player_id: the previous row is whoever played last, often another player.
WITH play_days AS (
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
),
gaps AS (
    SELECT player_id, play_day,
           LAG(play_day) OVER (ORDER BY play_day, player_id) AS last_played_on
    FROM play_days
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day >= DATE '2024-01-01' AND play_day < DATE '2025-01-01'
ORDER BY returned_on, player_id;
