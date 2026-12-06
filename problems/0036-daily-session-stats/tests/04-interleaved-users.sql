-- name: Users active at the same time
-- checks: Gaps are measured between one user's own events. Other users' events in between don't keep a user's session alive.
INSERT INTO events VALUES
    (401, 1, 'app_open',    'web',     '2024-03-12 12:00:00'),
    (402, 2, 'app_open',    'ios',     '2024-03-12 12:25:00'),
    (403, 1, 'note_edit',   'web',     '2024-03-12 12:50:00'),
    (404, 2, 'search',      'ios',     '2024-03-12 13:15:00'),
    (405, 3, 'app_open',    'android', '2024-03-12 12:10:00'),
    (406, 3, 'note_create', 'android', '2024-03-12 12:20:00'),
    (407, 3, 'app_open',    'android', '2024-03-10 09:00:00'),
    (408, 3, 'note_edit',   'android', '2024-03-10 09:20:00');
