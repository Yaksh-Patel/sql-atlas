-- Groups by player alone, so modes played on different days add up, and shows the first day.
SELECT mp.player_id,
       MIN(m.started_at::date) AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id
HAVING COUNT(DISTINCT m.mode) >= 3;
