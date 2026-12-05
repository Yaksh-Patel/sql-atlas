-- name: Sort order
-- checks: Rows come out by date, then platform alphabetically (android, ios, web), although the data is stored in the opposite order.
INSERT INTO events VALUES
    (601, 1, 'web',     '2024-06-15 20:00:00'),
    (602, 2, 'ios',     '2024-06-15 19:00:00'),
    (603, 3, 'android', '2024-06-15 18:00:00'),
    (604, 4, 'web',     '2024-06-12 17:00:00'),
    (605, 5, 'web',     '2024-06-12 16:00:00'),
    (606, 1, 'ios',     '2024-06-12 15:00:00'),
    (607, 2, 'android', '2024-06-12 14:00:00'),
    (608, 3, 'web',     '2024-06-10 13:00:00'),
    (609, 4, 'android', '2024-06-10 12:00:00');
