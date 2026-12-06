-- name: All single-event sessions, then none
-- checks: A date whose sessions are all one event long has a median of 0.00 and 100.0 per cent; a date with no single-event sessions shows 0.0 per cent. Stats are per session, not per event.
INSERT INTO events VALUES
    (501, 1, 'app_open',    'web',     '2024-10-07 08:00:00'),
    (502, 2, 'app_open',    'ios',     '2024-10-07 09:00:00'),
    (503, 1, 'search',      'web',     '2024-10-07 12:00:00'),
    (504, 3, 'app_open',    'android', '2024-10-07 20:00:00'),
    (505, 1, 'app_open',    'web',     '2024-10-08 08:00:00'),
    (506, 1, 'note_edit',   'web',     '2024-10-08 08:10:00'),
    (507, 2, 'app_open',    'ios',     '2024-10-08 09:00:00'),
    (508, 2, 'note_create', 'ios',     '2024-10-08 09:05:00'),
    (509, 2, 'note_edit',   'ios',     '2024-10-08 09:06:00');
