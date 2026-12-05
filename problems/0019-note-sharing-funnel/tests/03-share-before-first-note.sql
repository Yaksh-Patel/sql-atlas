-- name: Shares before the first note
-- checks: A share that happens before the user's first note doesn't reach step 3, and a share by a user who never wrote a note doesn't either.
INSERT INTO users VALUES
    (31, '2024-03-03 09:00:00'),
    (32, '2024-03-08 15:00:00'),
    (33, '2024-03-15 11:00:00'),
    (34, '2024-03-22 20:00:00');
INSERT INTO events VALUES
    (301, 31, 'note_share',  '2024-03-03 09:30:00'),
    (302, 31, 'app_open',    '2024-03-05 10:00:00'),
    (303, 32, 'note_share',  '2024-03-08 15:20:00'),
    (304, 32, 'note_create', '2024-03-09 10:00:00'),
    (305, 32, 'note_edit',   '2024-03-09 10:30:00'),
    (306, 33, 'note_create', '2024-03-15 11:10:00'),
    (307, 33, 'note_share',  '2024-03-16 09:00:00'),
    (308, 34, 'note_create', '2024-03-22 20:15:00');
