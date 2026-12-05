-- name: Busy signup week
-- checks: Activity in the signup week itself doesn't make a user retained, however much there is.
INSERT INTO users VALUES
    (31, '2024-06-03 08:00:00'),
    (32, '2024-06-04 12:00:00'),
    (33, '2024-06-05 17:30:00');
INSERT INTO events VALUES
    (301, 31, 'note_create', '2024-06-03 08:10:00'),
    (302, 31, 'note_edit',   '2024-06-04 09:00:00'),
    (303, 31, 'app_open',    '2024-06-05 09:00:00'),
    (304, 31, 'note_share',  '2024-06-06 09:00:00'),
    (305, 31, 'app_open',    '2024-06-07 09:00:00'),
    (306, 32, 'note_create', '2024-06-05 13:00:00'),
    (307, 32, 'search',      '2024-06-06 14:00:00'),
    (308, 33, 'note_create', '2024-06-06 10:00:00'),
    (309, 33, 'app_open',    '2024-06-11 08:00:00');
