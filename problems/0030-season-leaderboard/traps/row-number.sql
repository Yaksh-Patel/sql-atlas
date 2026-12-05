-- ROW_NUMBER() gives tied players different positions (1, 2, 3, 4 instead of 1, 2, 2, 4).
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
)
SELECT ROW_NUMBER() OVER (ORDER BY best_points DESC, player_id) AS position,
       player_id,
       best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, player_id;
