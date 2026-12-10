-- Forgets the season filter, so other seasons' ratings join in: players appear once per season and are compared with other seasons' ratings.
SELECT p.player_id,
       p.region,
       r.rating,
       PERCENT_RANK() OVER w AS share_below,
       CUME_DIST()    OVER w AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating);
