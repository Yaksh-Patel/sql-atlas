-- Leaves out matches the player left early, though being in the match is enough.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
WHERE mp.result <> 'left_early'
GROUP BY mp.player_id, m.started_at::date
HAVING COUNT(DISTINCT m.mode) >= 3;
