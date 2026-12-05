-- name: Late-week signups
-- checks: Week 1 is the calendar week after the cohort week, not days 7 to 13 after each user's signup.
INSERT INTO users VALUES
    (51, '2024-04-07 21:00:00'),
    (52, '2024-04-01 08:00:00'),
    (53, '2024-04-03 13:00:00'),
    (54, '2024-04-06 15:00:00'),
    (55, '2024-04-12 10:00:00');
INSERT INTO events VALUES
    (501, 51, 'app_open',    '2024-04-08 07:30:00'),
    (502, 51, 'note_create', '2024-04-10 19:00:00'),
    (503, 52, 'search',      '2024-04-09 12:00:00'),
    (504, 53, 'note_create', '2024-04-06 11:00:00'),
    (505, 54, 'app_open',    '2024-04-14 18:00:00'),
    (506, 55, 'note_create', '2024-04-12 10:30:00'),
    (507, 55, 'app_open',    '2024-04-22 09:00:00');
