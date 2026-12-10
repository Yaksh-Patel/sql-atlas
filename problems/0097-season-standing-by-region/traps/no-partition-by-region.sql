-- Leaves out PARTITION BY region, so every player is compared with the whole season instead of their own region.
SELECT p.player_id,
       p.region,
       r.rating,
       PERCENT_RANK() OVER w AS share_below,
       CUME_DIST()    OVER w AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WHERE r.season_id = 2503
WINDOW w AS (ORDER BY r.rating);
