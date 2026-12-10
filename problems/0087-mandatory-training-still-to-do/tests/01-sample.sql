-- name: Sample
-- checks: The example from the statement.
INSERT INTO employees VALUES
    (1, 'Maya Okonkwo',      '2019-04-01', NULL),
    (2, 'Tomasz Wierzbicki', '2021-09-13', NULL),
    (3, 'Priya Raman',       '2016-02-08', '2024-11-29'),
    (4, 'Callum Reid',       '2023-01-09', NULL),
    (5, 'Isabel Fonseca',    '2024-06-03', NULL),
    (6, 'Owen Pritchard',    '2025-02-17', NULL),
    (7, 'Hana Sato',         '2018-10-22', NULL);

INSERT INTO courses VALUES
    ('HS-101',  'Health and safety at work', true),
    ('DP-101',  'Data protection basics',    true),
    ('FA-201',  'First aid at work',         false),
    ('CAD-310', 'Advanced CAD modelling',    false);

INSERT INTO training_completions VALUES
    (1,  1,    NULL,           'HS-101',  '2024-03-04'),
    (2,  1,    NULL,           'DP-101',  '2024-03-05'),
    (3,  2,    NULL,           'HS-101',  '2022-01-10'),
    (4,  2,    NULL,           'FA-201',  '2023-05-15'),
    (5,  NULL, 'Ruth Delaney', 'DP-101',  '2025-01-20'),
    (6,  4,    NULL,           'CAD-310', '2024-07-01'),
    (7,  4,    NULL,           'FA-201',  '2024-09-12'),
    (8,  5,    NULL,           'DP-101',  '2024-06-10'),
    (9,  5,    NULL,           'DP-101',  '2025-06-11'),
    (10, 7,    NULL,           'HS-101',  '2019-01-07'),
    (11, 7,    NULL,           'DP-101',  '2019-01-08'),
    (12, 3,    NULL,           'HS-101',  '2016-03-01'),
    (13, NULL, 'Femi Adeyemi', 'FA-201',  '2025-03-03');
