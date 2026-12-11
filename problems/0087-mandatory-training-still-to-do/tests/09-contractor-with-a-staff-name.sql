-- name: A contractor with an employee's name
-- checks: A contractor's completion settles nothing even when the contractor has the same name as a current employee.
INSERT INTO employees VALUES
    (81, 'Ruth Delaney', '2021-04-12', NULL),
    (82, 'Kwame Asante', '2023-09-04', NULL),
    (83, 'Clara Novak',  '2019-02-18', '2024-06-28');

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true),
    ('FA-201', 'First aid at work',         false);

INSERT INTO training_completions VALUES
    (601, NULL, 'Ruth Delaney', 'HS-101', '2025-02-03'),
    (602, NULL, 'Ruth Delaney', 'DP-101', '2025-02-04'),
    (603, 81,   NULL,           'HS-101', '2021-04-19'),
    (604, NULL, 'Kwame Asante', 'HS-101', '2025-04-14'),
    (605, 82,   NULL,           'DP-101', '2023-09-11');
