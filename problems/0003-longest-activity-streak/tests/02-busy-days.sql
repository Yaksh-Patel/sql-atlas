-- name: Many events on the same day
-- checks: Several events on one date count as one active day and don't split or lengthen a streak.
INSERT INTO events VALUES
    (101, 1, 'app_open',    'web', '2024-06-10 08:00:00'),
    (102, 1, 'note_create', 'web', '2024-06-10 08:05:00'),
    (103, 1, 'note_edit',   'web', '2024-06-10 12:30:00'),
    (104, 1, 'search',      'web', '2024-06-10 19:45:00'),
    (105, 1, 'app_open',    'ios', '2024-06-11 07:10:00'),
    (106, 1, 'note_edit',   'ios', '2024-06-11 07:20:00'),
    (107, 1, 'note_share',  'ios', '2024-06-11 22:00:00'),
    (108, 1, 'app_open',    'web', '2024-06-12 09:00:00'),
    (109, 1, 'search',      'web', '2024-06-12 09:01:00'),
    (110, 2, 'app_open',    'android', '2024-06-10 18:00:00'),
    (111, 2, 'app_open',    'android', '2024-06-12 08:00:00'),
    (112, 2, 'note_create', 'android', '2024-06-12 08:10:00'),
    (113, 2, 'note_edit',   'android', '2024-06-12 08:20:00'),
    (114, 2, 'note_edit',   'android', '2024-06-12 08:30:00'),
    (115, 2, 'search',      'android', '2024-06-12 08:40:00');
