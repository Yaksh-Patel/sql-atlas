-- Builds both shares from ROW_NUMBER(), so players on the same rating get different shares instead of sharing one.
SELECT p.player_id,
       p.region,
       r.rating,
       COALESCE((ROW_NUMBER() OVER w - 1)::float8
                / NULLIF(COUNT(*) OVER (PARTITION BY p.region) - 1, 0), 0) AS share_below,
       (ROW_NUMBER() OVER w)::float8 / COUNT(*) OVER (PARTITION BY p.region) AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WHERE r.season_id = 2503
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating);
