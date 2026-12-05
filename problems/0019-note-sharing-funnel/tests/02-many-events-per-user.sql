-- name: Many events per user
-- checks: A user with several notes and several shares counts once at each step; steps count users, not events.
INSERT INTO users VALUES
    (21, '2024-03-04 10:00:00'),
    (22, '2024-03-12 13:30:00'),
    (23, '2024-03-18 07:45:00');
INSERT INTO events VALUES
    (201, 21, 'note_create', '2024-03-04 10:05:00'),
    (202, 21, 'note_create', '2024-03-04 11:40:00'),
    (203, 21, 'note_share',  '2024-03-05 09:00:00'),
    (204, 21, 'note_create', '2024-03-06 16:20:00'),
    (205, 21, 'note_share',  '2024-03-06 16:45:00'),
    (206, 21, 'note_create', '2024-03-09 08:10:00'),
    (207, 21, 'note_share',  '2024-03-10 12:00:00'),
    (208, 22, 'note_create', '2024-03-12 14:00:00'),
    (209, 22, 'note_edit',   '2024-03-12 14:30:00'),
    (210, 23, 'app_open',    '2024-03-18 07:46:00'),
    (211, 23, 'app_open',    '2024-03-19 08:00:00'),
    (212, 23, 'search',      '2024-03-19 08:02:00');
