-- No window functions: pair each player with everyone in their region that season, count the ones rated lower and the ones rated at or below, and divide.
WITH rated AS (
    SELECT p.player_id, p.region, r.rating
    FROM season_ratings r
    JOIN players p ON p.player_id = r.player_id
    WHERE r.season_id = 2503
)
SELECT a.player_id,
       a.region,
       a.rating,
       CASE WHEN COUNT(*) = 1 THEN 0
            ELSE COUNT(*) FILTER (WHERE b.rating < a.rating)::numeric / (COUNT(*) - 1)
       END AS share_below,
       COUNT(*) FILTER (WHERE b.rating <= a.rating)::numeric / COUNT(*) AS share_at_or_below
FROM rated a
JOIN rated b ON b.region = a.region
GROUP BY a.player_id, a.region, a.rating;
