-- LAG over players, not over distinct scores: the second of two tied players is 0 behind its twin.
WITH best AS (
    SELECT player_id, MAX(points) AS best_points
    FROM scores
    WHERE season_id = 2503
    GROUP BY player_id
)
SELECT RANK() OVER (ORDER BY best_points DESC) AS position,
       player_id,
       best_points,
       LAG(best_points) OVER (ORDER BY best_points DESC, player_id) - best_points AS points_behind
FROM best
ORDER BY position, player_id;
