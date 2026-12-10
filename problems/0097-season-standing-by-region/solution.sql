SELECT p.player_id,
       p.region,
       r.rating,
       -- Lowest rating first, so "below" means earlier in the window.
       PERCENT_RANK() OVER w AS share_below,
       CUME_DIST()    OVER w AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WHERE r.season_id = 2503
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating);
