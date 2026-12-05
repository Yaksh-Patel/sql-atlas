-- name: Many events per user
-- checks: Users with many events in a day, some at the same second, are still counted once per date and platform.
INSERT INTO events VALUES
    (401, 1, 'web',     '2024-06-11 09:00:00'),
    (402, 1, 'web',     '2024-06-11 09:01:00'),
    (403, 1, 'web',     '2024-06-11 09:05:00'),
    (404, 1, 'web',     '2024-06-11 14:30:00'),
    (405, 1, 'web',     '2024-06-11 22:10:00'),
    (406, 2, 'web',     '2024-06-11 12:00:00'),
    (407, 3, 'android', '2024-06-12 08:00:00'),
    (408, 3, 'android', '2024-06-12 08:00:00'),
    (409, 3, 'android', '2024-06-12 08:00:00'),
    (410, 4, 'android', '2024-06-12 08:00:00'),
    (411, 4, 'android', '2024-06-12 18:45:00');
