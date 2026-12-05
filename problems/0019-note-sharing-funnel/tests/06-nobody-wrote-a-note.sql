-- name: Nobody wrote a note
-- checks: With no one at step 2 the create rate is 0.0 and the share rate is NULL, even though one user shared a team note.
INSERT INTO users VALUES
    (61, '2024-03-02 10:00:00'),
    (62, '2024-03-09 11:00:00'),
    (63, '2024-03-16 12:00:00'),
    (64, '2024-03-23 13:00:00'),
    (65, '2024-02-20 09:00:00');
INSERT INTO events VALUES
    (601, 61, 'app_open',    '2024-03-02 10:01:00'),
    (602, 62, 'search',      '2024-03-09 11:05:00'),
    (603, 62, 'note_share',  '2024-03-10 09:00:00'),
    (604, 63, 'upgrade_view','2024-03-16 12:30:00'),
    (605, 65, 'note_create', '2024-03-05 08:00:00');
