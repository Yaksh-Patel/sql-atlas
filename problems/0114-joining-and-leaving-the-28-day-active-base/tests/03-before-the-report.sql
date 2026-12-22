-- name: Activity before the report
-- checks: Users active only in April are in the base when May starts and leave during May. Last active on 3 April means leaving on 1 May, on 4 April leaving on 2 May, and on 2 April already gone. A user active on 3 April and again on 1 May neither leaves nor joins.
INSERT INTO events VALUES
    (2301, 31, 'note_edit', 'ios', '2025-04-03 09:00:00'),
    (2308, 32, 'note_share', 'android', '2025-04-04 09:00:00'),
    (2303, 33, 'note_create', 'web', '2025-04-02 09:00:00'),
    (2310, 34, 'app_open', 'ios', '2025-04-03 12:00:00'),
    (2305, 34, 'note_create', 'ios', '2025-05-01 08:00:00'),
    (2312, 35, 'app_open', 'android', '2025-04-02 12:00:00'),
    (2307, 35, 'note_create', 'android', '2025-05-01 08:00:00'),
    (2302, 36, 'app_open', 'web', '2025-04-30 23:30:00'),
    (2309, 37, 'search', 'ios', '2025-01-15 10:00:00'),
    (2304, 37, 'app_open', 'ios', '2025-02-20 10:00:00'),
    (2311, 38, 'search', 'android', '2024-05-10 10:00:00'),
    (2306, 38, 'app_open', 'android', '2025-04-25 10:00:00');
