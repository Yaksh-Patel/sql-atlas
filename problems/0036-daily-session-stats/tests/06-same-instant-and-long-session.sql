-- name: Events at the same instant, and a long session
-- checks: Two events at the same timestamp are a two-event session of length 0, not a single-event session; a session longer than an hour is measured in full minutes (125, not 5); a session with many events still counts once.
INSERT INTO events VALUES
    (601, 1, 'app_open',    'web',     '2024-11-04 10:00:00'),
    (602, 1, 'note_create', 'web',     '2024-11-04 10:00:00'),
    (603, 2, 'app_open',    'ios',     '2024-11-04 13:00:00'),
    (604, 2, 'note_edit',   'ios',     '2024-11-04 13:25:00'),
    (605, 2, 'note_edit',   'ios',     '2024-11-04 13:50:00'),
    (606, 2, 'note_edit',   'ios',     '2024-11-04 14:15:00'),
    (607, 2, 'search',      'ios',     '2024-11-04 14:40:00'),
    (608, 2, 'note_share',  'ios',     '2024-11-04 15:05:00'),
    (609, 3, 'app_open',    'android', '2024-11-04 16:00:00'),
    (610, 3, 'app_open',    'android', '2024-11-04 16:31:00'),
    (611, 3, 'search',      'android', '2024-11-04 16:31:00'),
    (612, 3, 'note_edit',   'android', '2024-11-04 16:45:00');
