-- name: What counts as mandatory
-- checks: Only courses flagged mandatory in this catalogue are owed (here a different set from the sample, including one nobody has taken); optional courses missing from someone's record don't appear.
INSERT INTO employees VALUES
    (51, 'Freya Lindqvist', '2019-01-07', NULL),
    (52, 'Kofi Boateng',    '2022-05-03', NULL),
    (53, 'Ana Ribeiro',     '2024-11-11', NULL);

INSERT INTO courses VALUES
    ('HS-101',  'Health and safety at work', false),
    ('DP-101',  'Data protection basics',    true),
    ('FIRE-01', 'Fire warden awareness',     true),
    ('FA-201',  'First aid at work',         false),
    ('CAD-310', 'Advanced CAD modelling',    false);

INSERT INTO training_completions VALUES
    (401, 51, NULL, 'DP-101',  '2019-01-14'),
    (402, 51, NULL, 'HS-101',  '2019-01-15'),
    (403, 52, NULL, 'DP-101',  '2022-05-10'),
    (404, 52, NULL, 'FIRE-01', '2025-02-24'),
    (405, 53, NULL, 'CAD-310', '2025-01-20');
