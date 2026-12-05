-- name: Sort order
-- checks: Rows are sorted by streak_days descending, and users with equal streaks by user_id ascending.
INSERT INTO events VALUES
    (701, 7, 'app_open', 'web',     '2024-11-01 10:00:00'),
    (702, 7, 'app_open', 'web',     '2024-11-02 10:00:00'),
    (703, 2, 'app_open', 'ios',     '2024-11-01 10:00:00'),
    (704, 2, 'app_open', 'ios',     '2024-11-02 10:00:00'),
    (705, 2, 'app_open', 'ios',     '2024-11-03 10:00:00'),
    (706, 2, 'app_open', 'ios',     '2024-11-04 10:00:00'),
    (707, 2, 'app_open', 'ios',     '2024-11-05 10:00:00'),
    (708, 5, 'search',   'android', '2024-11-10 10:00:00'),
    (709, 5, 'search',   'android', '2024-11-11 10:00:00'),
    (710, 9, 'app_open', 'web',     '2024-11-20 10:00:00'),
    (711, 9, 'app_open', 'web',     '2024-11-21 10:00:00'),
    (712, 9, 'app_open', 'web',     '2024-11-22 10:00:00'),
    (713, 9, 'app_open', 'web',     '2024-11-23 10:00:00'),
    (714, 9, 'app_open', 'web',     '2024-11-24 10:00:00'),
    (715, 1, 'note_edit','web',     '2024-11-15 10:00:00'),
    (716, 1, 'note_edit','web',     '2024-11-16 10:00:00'),
    (717, 1, 'note_edit','web',     '2024-11-17 10:00:00');
