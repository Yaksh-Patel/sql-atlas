-- Filters on the different modes but shows COUNT(mode), which counts every match, so replays inflate modes_played.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id, m.started_at::date
HAVING COUNT(DISTINCT m.mode) >= 3;
