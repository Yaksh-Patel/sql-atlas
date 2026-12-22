-- Groups by the day number within the month, so the 14th of June and the 14th of July become one day.
SELECT mp.player_id,
       MIN(m.started_at::date) AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id, EXTRACT(DAY FROM m.started_at)
HAVING COUNT(DISTINCT m.mode) >= 3;
