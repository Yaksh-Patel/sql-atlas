-- name: Many events in week 1
-- checks: A user with many events in week 1 is one retained user.
INSERT INTO users VALUES
    (71, '2024-07-01 09:00:00'),
    (72, '2024-07-02 10:00:00'),
    (73, '2024-07-03 11:00:00'),
    (74, '2024-07-04 12:00:00');
INSERT INTO events VALUES
    (701, 71, 'app_open',    '2024-07-08 08:00:00'),
    (702, 71, 'note_create', '2024-07-08 08:05:00'),
    (703, 71, 'note_edit',   '2024-07-09 13:00:00'),
    (704, 71, 'note_share',  '2024-07-10 17:20:00'),
    (705, 71, 'app_open',    '2024-07-12 09:00:00'),
    (706, 71, 'search',      '2024-07-14 21:00:00'),
    (707, 72, 'app_open',    '2024-07-11 07:45:00'),
    (708, 74, 'note_create', '2024-07-05 10:00:00'),
    (709, 74, 'note_edit',   '2024-07-06 10:00:00');
