-- name: Busy around a quiet week
-- checks: Plenty of activity just before and after the window is ignored; the only in-window activity is on the last day, 16 June, in the afternoon.
INSERT INTO events VALUES
    (501, 1, 'web',     '2024-06-08 10:00:00'),
    (502, 2, 'ios',     '2024-06-09 12:30:00'),
    (503, 3, 'android', '2024-06-09 21:15:00'),
    (504, 1, 'web',     '2024-06-16 13:40:00'),
    (505, 2, 'web',     '2024-06-16 17:05:00'),
    (506, 3, 'android', '2024-06-16 19:20:00'),
    (507, 1, 'ios',     '2024-06-17 08:00:00'),
    (508, 2, 'ios',     '2024-06-18 09:10:00'),
    (509, 4, 'web',     '2024-06-19 11:45:00');
