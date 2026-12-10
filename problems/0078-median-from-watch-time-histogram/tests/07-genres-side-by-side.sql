-- name: Genres side by side
-- checks: Three genres with buckets at the same and interleaving minutes and very different sizes: a running total that isn't restarted per genre puts the middle in the wrong place.
INSERT INTO watch_time_histogram VALUES
    ('drama',     10, 400),
    ('comedy',    10, 5),
    ('thriller',  10, 1),
    ('drama',     20, 100),
    ('comedy',    20, 5),
    ('thriller',  20, 1),
    ('drama',     30, 100),
    ('comedy',    30, 5),
    ('thriller',  30, 1),
    ('drama',     40, 401),
    ('comedy',    40, 6),
    ('thriller',  40, 1),
    ('thriller',  50, 1);
