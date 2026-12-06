-- Filters to 2024 before LAG runs, so a December 2023 play day is invisible and a January comeback looks like a first day.
WITH play_days AS (
    SELECT DISTINCT player_id, started_at::date AS play_day
    FROM sessions
    WHERE started_at >= '2024-01-01' AND started_at < '2025-01-01'
),
gaps AS (
    SELECT player_id, play_day,
           LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day) AS last_played_on
    FROM play_days
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
ORDER BY returned_on, player_id;
