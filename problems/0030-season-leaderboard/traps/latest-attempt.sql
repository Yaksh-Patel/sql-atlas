-- Takes each player's most recent attempt as their score, not their best one.
WITH best AS (
    SELECT DISTINCT ON (player_id) player_id, points AS best_points
    FROM scores
    WHERE season_id = 2503
    ORDER BY player_id, finished_at DESC
)
SELECT RANK() OVER (ORDER BY best_points DESC) AS position,
       player_id,
       best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, player_id;
