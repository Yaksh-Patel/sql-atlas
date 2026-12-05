-- name: Cohorts with nobody retained
-- checks: Cohorts where no one came back in week 1 still appear, with 0 retained and 0.0 per cent.
INSERT INTO users VALUES
    (21, '2024-05-06 10:00:00'),
    (22, '2024-05-09 15:30:00'),
    (23, '2024-05-14 09:00:00'),
    (24, '2024-05-16 18:20:00'),
    (25, '2024-05-22 07:45:00');
INSERT INTO events VALUES
    (201, 21, 'note_create', '2024-05-08 11:00:00'),
    (202, 23, 'app_open',    '2024-05-21 08:15:00'),
    (203, 24, 'note_create', '2024-05-17 10:00:00'),
    (204, 24, 'app_open',    '2024-05-29 09:30:00'),
    (205, 25, 'search',      '2024-05-24 16:00:00');
