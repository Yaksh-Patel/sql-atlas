-- Work both shares out from RANK() and counts: (rank − 1) / (players − 1), with NULLIF and COALESCE so a region of one gives 0, and a COUNT(*) whose default frame stops after the last tied player for "at or below".
SELECT p.player_id,
       p.region,
       r.rating,
       COALESCE((RANK() OVER w - 1)::float8
                / NULLIF(COUNT(*) OVER (PARTITION BY p.region) - 1, 0), 0) AS share_below,
       (COUNT(*) OVER w)::float8 / COUNT(*) OVER (PARTITION BY p.region) AS share_at_or_below
FROM season_ratings r
JOIN players p ON p.player_id = r.player_id
WHERE r.season_id = 2503
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating);
