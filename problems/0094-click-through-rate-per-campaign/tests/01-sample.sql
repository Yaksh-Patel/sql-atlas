-- name: Sample
-- checks: The example from the statement: days of very different sizes, a campaign re-run under the same name, a campaign with impressions but no clicks, and a campaign never served (no rows at all).
INSERT INTO campaigns VALUES
    (1, 'Spring bulbs',     'search'),
    (2, 'Herb kit launch',  'social'),
    (3, 'Houseplant care',  'display'),
    (4, 'Autumn trees',     'video'),
    (5, 'Spring bulbs',     'search'),
    (6, 'Seed swap',        'social'),
    (7, 'Cactus corner',    'display');

INSERT INTO daily_ad_stats VALUES
    (1, '2025-04-01', 12000, 240),
    (1, '2025-04-02',  3000,  15),
    (1, '2025-04-03',   500,  20),
    (2, '2025-04-01',  8000,  96),
    (2, '2025-04-02',  2000,  50),
    (3, '2025-04-02', 20000,  30),
    (3, '2025-04-03', 25000,  35),
    (5, '2025-04-14',  4000, 120),
    (5, '2025-04-15',  6000,  90),
    (6, '2025-04-15',   900,  27),
    (7, '2025-04-15',  1500,   0),
    (7, '2025-04-16',  1100,   0);
