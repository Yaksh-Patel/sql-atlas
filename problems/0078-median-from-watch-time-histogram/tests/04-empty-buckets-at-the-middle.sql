-- name: Empty buckets at the middle
-- checks: Buckets emptied to 0 plays sit exactly between the two middle plays of even totals, and at the start and end of the range; they hold no plays and must not move the median.
INSERT INTO watch_time_histogram VALUES
    ('drama',     0, 0),
    ('drama',    10, 3),
    ('drama',    11, 0),
    ('drama',    12, 0),
    ('drama',    30, 3),
    ('drama',   200, 0),
    ('comedy',   14, 50),
    ('comedy',   15, 0),
    ('comedy',   60, 50),
    ('sci_fi',    3, 0),
    ('sci_fi',   27, 4),
    ('sci_fi',   28, 0),
    ('sci_fi',   29, 4),
    ('sci_fi',   95, 0);
