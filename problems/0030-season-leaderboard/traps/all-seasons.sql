-- Forgets the season filter, so runs from earlier and later seasons count too.
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    GROUP BY player_id
)
SELECT RANK() OVER (ORDER BY best_points DESC) AS position,
       player_id,
       best_points,
       (SELECT MIN(b2.best_points) FROM best b2 WHERE b2.best_points > b.best_points) - b.best_points AS points_behind
FROM best b
ORDER BY position, player_id;
