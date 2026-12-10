-- name: Busy and quiet days
-- checks: One campaign with a huge launch day and a few tiny follow-up days with high rates; the average of the daily rates is far from the weighted rate, and every rate is under 1%, so whole-number division shows 0.
INSERT INTO campaigns VALUES
    (11, 'Rose season',   'display'),
    (12, 'Compost guide', 'video');

INSERT INTO daily_ad_stats VALUES
    (11, '2025-06-01', 90000, 450),
    (11, '2025-06-02',   200,   9),
    (11, '2025-06-03',   150,   6),
    (11, '2025-06-04',   100,   5),
    (12, '2025-06-01', 40000, 120),
    (12, '2025-06-02', 60000, 420);
