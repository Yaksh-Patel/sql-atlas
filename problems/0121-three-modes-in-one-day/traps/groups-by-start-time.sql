-- Groups by the exact start time instead of its date, so every match is its own group and nobody qualifies.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id, m.started_at
HAVING COUNT(DISTINCT m.mode) >= 3;
