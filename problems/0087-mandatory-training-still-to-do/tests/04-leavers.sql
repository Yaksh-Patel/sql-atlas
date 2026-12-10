-- name: Leavers
-- checks: People who have left (left_on set) owe nothing, even if they never did a single course; only current staff are listed.
INSERT INTO employees VALUES
    (41, 'Elif Demir',      '2015-09-01', '2023-03-31'),
    (42, 'Patrick Moore',   '2018-04-16', NULL),
    (43, 'Joanna Kowalska', '2020-06-08', '2025-08-29'),
    (44, 'Ibrahim Yusuf',   '2025-09-15', NULL);

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true);

INSERT INTO training_completions VALUES
    (301, 42, NULL, 'HS-101', '2018-04-23'),
    (302, 42, NULL, 'DP-101', '2018-04-24'),
    (303, 43, NULL, 'HS-101', '2020-06-15');
