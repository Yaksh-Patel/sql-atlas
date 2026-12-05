-- name: Signup window edges
-- checks: Signups at 00:00 on 1 March and late on 31 March are in the cohort; one second before March and midnight on 1 April are not.
INSERT INTO users VALUES
    (51, '2024-02-29 23:59:59'),
    (52, '2024-03-01 00:00:00'),
    (53, '2024-03-31 23:59:59'),
    (54, '2024-04-01 00:00:00'),
    (55, '2024-03-15 12:00:00');
INSERT INTO events VALUES
    (501, 51, 'note_create', '2024-03-01 08:00:00'),
    (502, 51, 'note_share',  '2024-03-01 09:00:00'),
    (503, 52, 'note_create', '2024-03-01 00:05:00'),
    (504, 52, 'note_share',  '2024-03-02 10:00:00'),
    (505, 53, 'note_create', '2024-04-01 00:10:00'),
    (506, 54, 'note_create', '2024-04-01 00:30:00'),
    (507, 54, 'note_share',  '2024-04-01 01:00:00'),
    (508, 55, 'app_open',    '2024-03-15 12:01:00');
