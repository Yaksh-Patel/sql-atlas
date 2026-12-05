-- name: No consecutive days
-- checks: Users who were never active two days running each have a streak of 1, starting on their first active date.
INSERT INTO events VALUES
    (601, 5, 'app_open', 'web',     '2024-10-03 10:00:00'),
    (602, 5, 'app_open', 'web',     '2024-10-01 10:00:00'),
    (603, 5, 'app_open', 'web',     '2024-10-05 10:00:00'),
    (604, 3, 'search',   'ios',     '2024-10-08 10:00:00'),
    (605, 3, 'search',   'ios',     '2024-10-02 10:00:00'),
    (606, 1, 'app_open', 'android', '2024-10-09 10:00:00');
