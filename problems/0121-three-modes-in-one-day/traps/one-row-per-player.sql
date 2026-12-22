-- Keeps only each player's first qualifying day, so a second badge is lost.
SELECT DISTINCT ON (player_id) player_id, play_day, modes_played
FROM (
    SELECT mp.player_id,
           m.started_at::date AS play_day,
           COUNT(DISTINCT m.mode) AS modes_played
    FROM match_players AS mp
    JOIN matches AS m ON m.match_id = mp.match_id
    GROUP BY mp.player_id, m.started_at::date
    HAVING COUNT(DISTINCT m.mode) >= 3
) AS badges
ORDER BY player_id, play_day;
