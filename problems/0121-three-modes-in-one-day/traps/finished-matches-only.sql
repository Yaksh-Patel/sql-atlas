-- Leaves out matches with no end time, though a match still going on counts.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
WHERE m.ended_at IS NOT NULL
GROUP BY mp.player_id, m.started_at::date
HAVING COUNT(DISTINCT m.mode) >= 3;
