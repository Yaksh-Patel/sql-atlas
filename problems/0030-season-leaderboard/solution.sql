WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
),
levels AS (
    -- one row per distinct best score, with the next higher score beside it
    SELECT best_points,
           LAG(best_points) OVER (ORDER BY best_points DESC) AS points_above
    FROM (SELECT DISTINCT best_points FROM best) d
)
SELECT RANK() OVER (ORDER BY b.best_points DESC) AS position,
       b.player_id,
       b.best_points,
       l.points_above - b.best_points AS points_behind
FROM best b
JOIN levels l ON l.best_points = b.best_points
ORDER BY position, b.player_id;
