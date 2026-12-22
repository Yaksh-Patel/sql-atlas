-- Number each player's modes within a day with DENSE_RANK (a repeated mode gets the same number); the highest number is how many there are.
WITH numbered AS (
    SELECT mp.player_id, m.started_at::date AS play_day,
           DENSE_RANK() OVER (PARTITION BY mp.player_id, m.started_at::date ORDER BY m.mode) AS mode_no
    FROM match_players AS mp
    JOIN matches AS m ON m.match_id = mp.match_id
)
SELECT player_id, play_day, MAX(mode_no) AS modes_played
FROM numbered
GROUP BY player_id, play_day
HAVING MAX(mode_no) >= 3;
