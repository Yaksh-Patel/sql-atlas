-- name: One heavy bucket
-- checks: Most plays sit in a single bucket while the other buckets hold a few plays each, so the median of the minute values themselves (ignoring the counts) is far from the true median.
INSERT INTO watch_time_histogram VALUES
    ('comedy',   2, 3),
    ('comedy',   4, 2),
    ('comedy',   6, 1),
    ('comedy',  22, 48000),
    ('comedy',  71, 1),
    ('comedy',  88, 2),
    ('comedy', 140, 1),
    ('drama',    1, 9000),
    ('drama',   45, 10),
    ('drama',   80, 12),
    ('drama',  150, 15);
