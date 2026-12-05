-- name: One user, several platforms in a day
-- checks: A user active on web and ios on the same date counts once on each platform, and once only on each.
INSERT INTO events VALUES
    (301, 1, 'web',     '2024-06-14 09:00:00'),
    (302, 1, 'ios',     '2024-06-14 09:30:00'),
    (303, 1, 'android', '2024-06-14 20:00:00'),
    (304, 2, 'ios',     '2024-06-14 08:00:00'),
    (305, 2, 'web',     '2024-06-14 10:00:00'),
    (306, 2, 'web',     '2024-06-14 10:02:00'),
    (307, 3, 'web',     '2024-06-14 11:00:00'),
    (308, 1, 'web',     '2024-06-15 07:00:00'),
    (309, 1, 'web',     '2024-06-15 07:05:00');
