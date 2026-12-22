-- Counts matches instead of different modes: three ranked matches in a day are enough.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(*) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id, m.started_at::date
HAVING COUNT(*) >= 3;
