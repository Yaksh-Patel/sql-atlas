-- Checks that three modes were played that day by anybody, not by this player, so everyone who played on such a day is listed.
SELECT mp.player_id,
       m.started_at::date AS play_day,
       COUNT(DISTINCT m.mode) AS modes_played
FROM match_players AS mp
JOIN matches AS m ON m.match_id = mp.match_id
WHERE m.started_at::date IN (
    SELECT started_at::date
    FROM matches
    GROUP BY started_at::date
    HAVING COUNT(DISTINCT mode) >= 3
)
GROUP BY mp.player_id, m.started_at::date;
