-- name: Around midnight
-- checks: Days are calendar dates, not 24-hour windows: 23:59:59 and 00:00:00 are different days, and events 36 hours apart on consecutive dates continue a streak.
INSERT INTO events VALUES
    (501, 1, 'app_open', 'web',     '2024-04-01 23:59:59'),
    (502, 1, 'app_open', 'web',     '2024-04-02 00:00:00'),
    (503, 1, 'app_open', 'web',     '2024-04-03 12:00:00'),
    (504, 2, 'app_open', 'ios',     '2024-04-05 09:00:00'),
    (505, 2, 'app_open', 'ios',     '2024-04-06 21:00:00'),
    (506, 2, 'app_open', 'ios',     '2024-04-07 20:00:00'),
    (507, 2, 'app_open', 'ios',     '2024-04-08 22:30:00'),
    (508, 3, 'search',   'android', '2024-04-10 00:00:00'),
    (509, 3, 'search',   'android', '2024-04-10 23:59:59'),
    (510, 3, 'search',   'android', '2024-04-12 00:00:00');
