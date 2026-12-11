-- name: Same moment, and other years
-- checks: A share at exactly the same moment as the first note is not strictly later, so it doesn't reach step 3; signups in March 2023 and March 2025 are not in the cohort.
INSERT INTO users VALUES
    (61, '2024-03-10 09:00:00'),
    (62, '2024-03-11 14:20:00'),
    (63, '2023-03-15 08:00:00'),
    (64, '2025-03-02 19:45:00');
INSERT INTO events VALUES
    (601, 61, 'note_create', '2024-03-10 10:00:00'),
    (602, 61, 'note_share',  '2024-03-10 10:00:00'),
    (603, 62, 'note_create', '2024-03-11 15:00:00'),
    (604, 62, 'note_share',  '2024-03-11 15:01:00'),
    (605, 63, 'note_create', '2023-03-15 08:30:00'),
    (606, 63, 'note_share',  '2023-03-16 08:30:00'),
    (607, 64, 'note_create', '2025-03-02 20:00:00');
