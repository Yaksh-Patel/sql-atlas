-- name: Shares again after the first note
-- checks: A user who shared a team note first, then wrote a note and shared again, reaches step 3; only a share after the first note matters.
INSERT INTO users VALUES
    (41, '2024-03-06 08:00:00'),
    (42, '2024-03-13 12:00:00'),
    (43, '2024-03-25 17:30:00');
INSERT INTO events VALUES
    (401, 41, 'note_share',  '2024-03-06 08:20:00'),
    (402, 41, 'note_create', '2024-03-07 09:00:00'),
    (403, 41, 'note_share',  '2024-03-08 14:00:00'),
    (404, 42, 'note_share',  '2024-03-13 12:10:00'),
    (405, 42, 'note_create', '2024-03-14 10:00:00'),
    (406, 43, 'note_create', '2024-03-25 18:00:00'),
    (407, 43, 'note_share',  '2024-03-25 18:40:00');
