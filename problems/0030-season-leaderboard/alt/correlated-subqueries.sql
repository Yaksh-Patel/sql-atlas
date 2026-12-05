-- No window functions: count the players with a higher best, and look up the lowest higher best.
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
)
SELECT 1 + (SELECT COUNT(*) FROM best b2 WHERE b2.best_points > b.best_points) AS position,
       b.player_id,
       b.best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, b.player_id;
