-- name: Even totals
-- checks: Four genres with an even number of plays whose two middle plays are in different buckets, giving medians that end in .5; taking only one middle play or dividing by 2 on integers both fail.
INSERT INTO watch_time_histogram VALUES
    ('thriller',  18, 120),
    ('thriller',  33, 380),
    ('thriller',  64, 500),
    ('thriller', 101, 200),
    ('sci_fi',     5, 1),
    ('sci_fi',   120, 1),
    ('drama',     40, 2500),
    ('drama',     41, 1500),
    ('drama',     44, 3999),
    ('drama',     52, 1),
    ('comedy',     9, 7),
    ('comedy',    12, 3),
    ('comedy',    19, 5),
    ('comedy',    26, 5);
