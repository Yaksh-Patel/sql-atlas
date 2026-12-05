-- Ranks attempts instead of players, so every extra run by a better player pushes everyone below further down.
WITH ranked AS (
    SELECT player_id, points,
           RANK() OVER (ORDER BY points DESC) AS attempt_rank
    FROM scores
    WHERE season_id = 2503
),
best AS (
    SELECT player_id, MIN(attempt_rank) AS position, MAX(points) AS best_points
    FROM ranked
    GROUP BY player_id
)
SELECT position, player_id, best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, player_id;
