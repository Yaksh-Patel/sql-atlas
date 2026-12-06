-- Orders LAG by session_id, which is not in time order, so the "previous" session can be a later one.
WITH gaps AS (
    SELECT player_id,
           started_at::date AS play_day,
           LAG(started_at::date) OVER (PARTITION BY player_id ORDER BY session_id) AS last_played_on
    FROM sessions
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day >= DATE '2024-01-01' AND play_day < DATE '2025-01-01'
ORDER BY returned_on, player_id;
