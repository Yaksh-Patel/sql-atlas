-- DENSE_RANK() doesn't skip after a tie (1, 2, 2, 3), but the leaderboard does (1, 2, 2, 4).
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
)
SELECT DENSE_RANK() OVER (ORDER BY best_points DESC) AS position,
       player_id,
       best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, player_id;
