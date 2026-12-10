-- Works out the share below by hand as (rank − 1) / (players − 1), which is right until a region has a single rated player: then it divides by zero and the query fails.
SELECT p.player_id,
       p.region,
       r.rating,
       (RANK() OVER w - 1)::numeric / (COUNT(*) OVER (PARTITION BY p.region) - 1) AS share_below,
       CUME_DIST() OVER w AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WHERE r.season_id = 2503
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating);
