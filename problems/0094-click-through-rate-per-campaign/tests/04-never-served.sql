-- name: Never served
-- checks: Two campaigns with no rows in daily_ad_stats at all: each still has a row, with 0 impressions, 0 clicks and a NULL rate (not 0.00).
INSERT INTO campaigns VALUES
    (31, 'Christmas wreaths', 'email'),
    (32, 'Winter pansies',    'display'),
    (33, 'Gift cards',        'search');

INSERT INTO daily_ad_stats VALUES
    (33, '2025-12-01', 7000, 91),
    (33, '2025-12-02', 5000, 84);
