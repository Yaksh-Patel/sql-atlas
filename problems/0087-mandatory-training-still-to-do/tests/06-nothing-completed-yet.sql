-- name: Nothing completed yet
-- checks: The completions table is empty, so every current employee owes every mandatory course, including people with no completions at all.
INSERT INTO employees VALUES
    (61, 'Bethan Hughes',  '2025-01-06', NULL),
    (62, 'Luca Romano',    '2025-01-06', NULL),
    (63, 'Zara Iqbal',     '2021-03-15', '2024-12-20');

INSERT INTO courses VALUES
    ('HS-101', 'Health and safety at work', true),
    ('DP-101', 'Data protection basics',    true),
    ('EQ-101', 'Equality and inclusion',    true),
    ('FA-201', 'First aid at work',         false);
