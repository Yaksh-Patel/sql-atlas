-- Remove the repeats first, leaving one row per player, day and mode; then a plain COUNT(*) counts modes.
WITH modes AS (
    SELECT DISTINCT mp.player_id, m.started_at::date AS play_day, m.mode
    FROM match_players AS mp
    JOIN matches AS m ON m.match_id = mp.match_id
)
SELECT player_id, play_day, COUNT(*) AS modes_played
FROM modes
GROUP BY player_id, play_day
HAVING COUNT(*) >= 3;
