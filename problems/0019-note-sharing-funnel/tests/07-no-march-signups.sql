-- name: No March signups
-- checks: When nobody signed up in March there is still one row: three zero counts and two NULL percentages.
INSERT INTO users VALUES
    (71, '2024-02-28 18:00:00'),
    (72, '2024-04-03 09:00:00');
INSERT INTO events VALUES
    (701, 71, 'note_create', '2024-03-02 10:00:00'),
    (702, 71, 'note_share',  '2024-03-03 10:00:00'),
    (703, 72, 'note_create', '2024-04-03 09:30:00');
