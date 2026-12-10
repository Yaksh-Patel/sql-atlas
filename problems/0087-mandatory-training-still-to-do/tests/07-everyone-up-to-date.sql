-- name: Everyone up to date
-- checks: Every current employee has finished every mandatory course (some twice, some alongside contractors); the only gaps belong to a leaver and to optional courses, so the result is empty.
INSERT INTO employees VALUES
    (71, 'Imogen Clarke',  '2017-02-13', NULL),
    (72, 'Tariq Hassan',   '2020-10-05', NULL),
    (73, 'Megan Price',    '2016-05-23', '2022-01-31');

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true),
    ('FA-201', 'First aid at work',         false);

INSERT INTO training_completions VALUES
    (501, 71,   NULL,           'HS-101', '2017-02-20'),
    (502, 71,   NULL,           'DP-101', '2017-02-21'),
    (503, 71,   NULL,           'DP-101', '2024-02-19'),
    (504, 72,   NULL,           'HS-101', '2020-10-12'),
    (505, 72,   NULL,           'DP-101', '2020-10-13'),
    (506, NULL, 'Ruth Delaney', 'HS-101', '2025-02-03');
