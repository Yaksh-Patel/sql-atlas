-- name: Equally long streaks
-- checks: When a user has several streaks of the longest length, the earliest one is reported.
INSERT INTO events VALUES
    (401, 1, 'app_open', 'web',     '2024-03-10 09:00:00'),
    (402, 1, 'app_open', 'web',     '2024-03-11 09:00:00'),
    (403, 1, 'app_open', 'web',     '2024-03-12 09:00:00'),
    (404, 1, 'app_open', 'web',     '2024-01-05 09:00:00'),
    (405, 1, 'app_open', 'web',     '2024-01-06 09:00:00'),
    (406, 1, 'app_open', 'web',     '2024-01-07 09:00:00'),
    (407, 1, 'app_open', 'web',     '2024-05-01 09:00:00'),
    (408, 2, 'search',   'ios',     '2024-02-20 17:00:00'),
    (409, 2, 'search',   'ios',     '2024-02-09 17:00:00'),
    (410, 2, 'search',   'ios',     '2024-02-02 17:00:00'),
    (411, 3, 'app_open', 'android', '2024-08-01 08:00:00'),
    (412, 3, 'app_open', 'android', '2024-08-02 08:00:00'),
    (413, 3, 'app_open', 'android', '2024-07-01 08:00:00'),
    (414, 3, 'app_open', 'android', '2024-07-02 08:00:00');
