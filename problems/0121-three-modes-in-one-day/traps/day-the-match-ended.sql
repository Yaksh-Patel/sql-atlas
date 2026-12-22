-- Uses the date the match ended: one that runs past midnight moves to the next day, and one still going on has no day.
SELECT mp.player_id,
       m.ended_at::date AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
GROUP BY mp.player_id, m.ended_at::date
HAVING COUNT(DISTINCT m.mode) >= 3;
