-- Ends the year with <= '2025-01-01', so a return on 1 January 2025 is counted as a 2024 comeback.
WITH play_days AS (
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
),
gaps AS (
    SELECT player_id, play_day,
           LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day) AS last_played_on
    FROM play_days
)
SELECT player_id,
       last_played_on,
       play_day                  AS returned_on,
       play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day >= DATE '2024-01-01'
  AND play_day <= DATE '2025-01-01'
ORDER BY returned_on, player_id;
