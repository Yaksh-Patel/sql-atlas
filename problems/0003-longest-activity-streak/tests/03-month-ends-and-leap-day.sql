-- name: Month ends and a leap day
-- checks: Streaks run across the end of a month, including 29 February in a leap year and 28 February in a common year.
INSERT INTO events VALUES
    (201, 1, 'app_open', 'web',     '2024-02-27 10:00:00'),
    (202, 1, 'app_open', 'web',     '2024-02-28 10:00:00'),
    (203, 1, 'app_open', 'web',     '2024-02-29 10:00:00'),
    (204, 1, 'app_open', 'web',     '2024-03-01 10:00:00'),
    (205, 1, 'app_open', 'web',     '2024-03-02 10:00:00'),
    (206, 2, 'search',   'ios',     '2024-01-30 15:00:00'),
    (207, 2, 'search',   'ios',     '2024-01-31 15:00:00'),
    (208, 2, 'search',   'ios',     '2024-02-01 15:00:00'),
    (209, 2, 'search',   'ios',     '2024-02-02 15:00:00'),
    (210, 3, 'app_open', 'android', '2023-02-26 09:00:00'),
    (211, 3, 'app_open', 'android', '2023-02-28 09:00:00'),
    (212, 3, 'app_open', 'android', '2023-03-01 09:00:00');
