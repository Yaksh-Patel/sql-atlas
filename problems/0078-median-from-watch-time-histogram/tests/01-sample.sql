-- name: Sample
-- checks: The example from the statement: an odd total (drama), an even total whose middle plays fall in different buckets (comedy, 34.5), an even total whose middle plays share a bucket (documentary), empty buckets, and a genre with no plays left (animation).
INSERT INTO watch_time_histogram VALUES
    ('drama',        41, 2),
    ('comedy',        8, 1),
    ('drama',        12, 3),
    ('documentary', 110, 2),
    ('comedy',       47, 2),
    ('animation',    15, 0),
    ('drama',        90, 2),
    ('comedy',       30, 0),
    ('documentary',  35, 2),
    ('comedy',       22, 3),
    ('drama',        25, 4),
    ('documentary',  70, 0),
    ('comedy',       65, 2),
    ('animation',    40, 0),
    ('documentary',  50, 6);
