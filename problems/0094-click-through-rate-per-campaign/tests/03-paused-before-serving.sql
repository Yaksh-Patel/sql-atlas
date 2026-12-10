-- name: Paused before serving
-- checks: A campaign that was switched on but never shown: its days are in the table with 0 impressions and 0 clicks, so its rate is NULL and dividing without NULLIF fails with a division-by-zero error.
INSERT INTO campaigns VALUES
    (21, 'Bare-root hedging', 'search'),
    (22, 'Pond plants',       'social');

INSERT INTO daily_ad_stats VALUES
    (21, '2025-10-06', 0, 0),
    (21, '2025-10-07', 0, 0),
    (21, '2025-10-08', 0, 0),
    (22, '2025-10-06', 3200, 64),
    (22, '2025-10-07', 2800, 70);
