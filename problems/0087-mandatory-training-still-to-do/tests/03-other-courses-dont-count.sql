-- name: Other courses don't count
-- checks: People with plenty of optional completions, or with one mandatory course done, still owe the mandatory courses they haven't finished; each employee-course pair is judged on its own.
INSERT INTO employees VALUES
    (31, 'Nadia Petrova',   '2019-05-20', NULL),
    (32, 'George Whitfield','2021-02-01', NULL),
    (33, 'Sun-hee Park',    '2023-10-16', NULL),
    (34, 'Marcus Adeleke',  '2016-07-04', NULL);

INSERT INTO courses VALUES
    ('HS-101',  'Health and safety at work', true),
    ('DP-101',  'Data protection basics',    true),
    ('FA-201',  'First aid at work',         false),
    ('CAD-310', 'Advanced CAD modelling',    false),
    ('PM-220',  'Project management',        false);

INSERT INTO training_completions VALUES
    (201, 31, NULL, 'FA-201',  '2020-01-13'),
    (202, 31, NULL, 'CAD-310', '2021-04-19'),
    (203, 31, NULL, 'PM-220',  '2022-10-03'),
    (204, 32, NULL, 'HS-101',  '2021-02-08'),
    (205, 32, NULL, 'PM-220',  '2023-03-27'),
    (206, 33, NULL, 'DP-101',  '2023-10-23'),
    (207, 34, NULL, 'HS-101',  '2016-07-11'),
    (208, 34, NULL, 'DP-101',  '2016-07-12'),
    (209, 34, NULL, 'FA-201',  '2019-09-30');
