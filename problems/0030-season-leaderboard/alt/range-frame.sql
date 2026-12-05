-- One pass of windows: a RANGE frame that stops one point above the current score finds the next higher best.
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
)
SELECT RANK() OVER w AS position,
       player_id,
       best_points,
       MIN(best_points) OVER (w RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) - best_points AS points_behind
FROM best
WINDOW w AS (ORDER BY best_points DESC)
ORDER BY position, player_id;
