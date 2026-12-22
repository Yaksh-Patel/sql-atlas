-- name: Close growth
-- checks: Growths that look the same once rounded: 34.998% and 35% both show as 35.0, and 12.04% and 12.00% both show as 12.0 at the third-place cut. The exact value decides, even when the other community is bigger or has the lower id.
INSERT INTO communities VALUES
    (231, 'Rose Pruners'),
    (232, 'Lino Printing'),
    (233, 'Weeknight Curries'),
    (234, 'Compost Club'),
    (235, 'Hand Quilting');

INSERT INTO community_monthly_posts VALUES
    (234, '2025-07-01', 121),
    (232, '2025-05-01', 540),
    (231, '2024-10-01', 10000),
    (235, '2025-01-01', 111),
    (232, '2024-04-01', 400),
    (235, '2024-07-01', 100),
    (231, '2024-04-01', 10001),
    (233, '2024-06-01', 2500),
    (234, '2024-07-01', 108),
    (233, '2025-06-01', 2800),
    (231, '2025-04-01', 13200),
    (231, '2025-10-01', 13801);
