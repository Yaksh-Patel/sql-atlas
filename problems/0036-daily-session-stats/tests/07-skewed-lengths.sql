-- name: One very long session
-- checks: The median ignores how long the longest session is; with an even number of sessions it is the mean of the middle two. A user can have several sessions on one date.
INSERT INTO events VALUES
    (701, 5, 'app_open',    'web',     '2024-06-03 08:00:00'),
    (702, 5, 'note_edit',   'web',     '2024-06-03 08:02:00'),
    (703, 5, 'app_open',    'web',     '2024-06-03 09:00:00'),
    (704, 5, 'note_edit',   'web',     '2024-06-03 09:04:00'),
    (705, 5, 'app_open',    'web',     '2024-06-03 12:00:00'),
    (706, 5, 'search',      'web',     '2024-06-03 12:06:00'),
    (707, 6, 'app_open',    'ios',     '2024-06-03 13:00:00'),
    (708, 6, 'note_edit',   'ios',     '2024-06-03 13:20:00'),
    (709, 6, 'note_edit',   'ios',     '2024-06-03 13:40:00'),
    (710, 6, 'note_edit',   'ios',     '2024-06-03 14:00:00'),
    (711, 6, 'note_edit',   'ios',     '2024-06-03 14:20:00'),
    (712, 6, 'note_edit',   'ios',     '2024-06-03 14:40:00'),
    (713, 6, 'note_edit',   'ios',     '2024-06-03 15:00:00'),
    (714, 6, 'note_edit',   'ios',     '2024-06-03 15:20:00'),
    (715, 6, 'note_edit',   'ios',     '2024-06-03 15:40:00'),
    (716, 6, 'note_share',  'ios',     '2024-06-03 16:00:00'),
    (717, 5, 'app_open',    'android', '2024-06-04 07:00:00'),
    (718, 5, 'search',      'android', '2024-06-04 07:01:30'),
    (719, 6, 'app_open',    'android', '2024-06-04 18:00:00'),
    (720, 7, 'app_open',    'web',     '2024-06-04 18:00:00'),
    (721, 7, 'note_edit',   'web',     '2024-06-04 18:45:00');
