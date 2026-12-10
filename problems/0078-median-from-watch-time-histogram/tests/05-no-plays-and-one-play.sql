-- name: No plays, one play
-- checks: Two genres with every bucket at 0 report total_plays 0 and a NULL median; a genre with a single play, and one with a single non-empty bucket, have that bucket's minutes as the median.
INSERT INTO watch_time_histogram VALUES
    ('animation',    5, 0),
    ('animation',   18, 0),
    ('animation',   44, 0),
    ('sci_fi',      72, 0),
    ('documentary', 63, 1),
    ('documentary', 12, 0),
    ('thriller',     9, 0),
    ('thriller',    48, 7340),
    ('thriller',    97, 0);
