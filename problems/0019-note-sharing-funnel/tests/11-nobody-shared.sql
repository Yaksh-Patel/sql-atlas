-- name: Note writers, but nobody shared
-- checks: Two users wrote a note and none shared one after it, so the share rate is 0.0, not blank: only a rate whose base is 0 is NULL.
INSERT INTO users VALUES
    (91, '2024-03-04 10:00:00'),
    (92, '2024-03-12 13:30:00'),
    (93, '2024-03-31 23:59:59');
INSERT INTO events VALUES
    (901, 91, 'note_create', '2024-03-04 10:05:00'),
    (902, 92, 'note_create', '2024-03-13 09:00:00'),
    (903, 92, 'note_share',  '2024-03-12 14:00:00');
