-- LAG over the sessions themselves, in time order: a second session on the same day sees a gap of 0, so each return day still appears once.
WITH gaps AS (
    SELECT player_id,
           started_at::date AS play_day,
           LAG(started_at::date) OVER (PARTITION BY player_id ORDER BY started_at, session_id) AS last_played_on
    FROM sessions
)
SELECT player_id, last_played_on, play_day AS returned_on, play_day - last_played_on AS days_away
FROM gaps
WHERE play_day - last_played_on >= 14
  AND play_day BETWEEN DATE '2024-01-01' AND DATE '2024-12-31'
ORDER BY returned_on, player_id;
