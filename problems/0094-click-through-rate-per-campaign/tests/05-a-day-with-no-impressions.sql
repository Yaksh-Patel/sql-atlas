-- name: A day with no impressions
-- checks: A campaign paused for one day in the middle (0 impressions that day) next to days that ran; the pause adds nothing to either sum, while a daily-rate average skips it and weighs the small days equally.
INSERT INTO campaigns VALUES
    (41, 'Tomato growbags', 'search');

INSERT INTO daily_ad_stats VALUES
    (41, '2025-05-10', 2400, 60),
    (41, '2025-05-11',    0,  0),
    (41, '2025-05-12',  600, 33),
    (41, '2025-05-13', 7000, 70);
