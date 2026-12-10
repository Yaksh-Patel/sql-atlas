-- name: Contractors on the courses
-- checks: Contractors (NULL employee_id) have completed two of the three mandatory courses; employees missing those courses must still be listed, not dropped by a NULL in a NOT IN list.
INSERT INTO employees VALUES
    (21, 'Aisha Mensah',    '2020-03-02', NULL),
    (22, 'Rory Gallagher',  '2022-08-15', NULL),
    (23, 'Lena Hoffmann',   '2017-11-06', NULL),
    (24, 'Dev Malhotra',    '2024-01-08', NULL);

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true),
    ('EQ-101', 'Equality and inclusion',    true),
    ('FA-201', 'First aid at work',         false);

INSERT INTO training_completions VALUES
    (101, NULL, 'Ruth Delaney',  'HS-101', '2025-02-03'),
    (102, NULL, 'Ruth Delaney',  'DP-101', '2025-02-04'),
    (103, NULL, 'Kwame Asante',  'HS-101', '2025-04-14'),
    (104, 21,   NULL,            'HS-101', '2020-03-09'),
    (105, 21,   NULL,            'DP-101', '2020-03-10'),
    (106, 21,   NULL,            'EQ-101', '2021-06-01'),
    (107, 22,   NULL,            'EQ-101', '2022-09-01'),
    (108, 23,   NULL,            'HS-101', '2018-01-15'),
    (109, 24,   NULL,            'DP-101', '2024-01-22');
