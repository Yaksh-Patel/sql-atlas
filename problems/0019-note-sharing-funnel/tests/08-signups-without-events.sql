-- name: Signups without events
-- checks: Users who signed up and never did anything still count at step 1 and in the create rate's denominator.
INSERT INTO users VALUES
    (81, '2024-03-01 09:00:00'),
    (82, '2024-03-07 10:00:00'),
    (83, '2024-03-14 11:00:00'),
    (84, '2024-03-21 12:00:00'),
    (85, '2024-03-28 13:00:00');
INSERT INTO events VALUES
    (801, 81, 'note_create', '2024-03-01 09:10:00'),
    (802, 81, 'note_share',  '2024-03-01 09:40:00'),
    (803, 82, 'note_create', '2024-03-08 08:00:00'),
    (804, 83, 'app_open',    '2024-03-14 11:02:00');
