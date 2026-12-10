-- name: Withdrawn visit types
-- checks: Two withdrawn visit types with plenty of completed March visits are left out of the grid, while an active type with none stays in with 0.
INSERT INTO clinics VALUES
    (1, 'Harbourside', 'Kestwick'),
    (2, 'Eastgate',    'Kestwick');
INSERT INTO visit_types VALUES
    ('dental_checkup', 'Dental check-up', true),
    ('dental_hygiene', 'Dental hygiene',  true),
    ('posture_class',  'Posture class',   false),
    ('sports_massage', 'Sports massage',  false);
INSERT INTO appointments VALUES
    (5301, 1300, 1, 'dental_checkup', 'completed', '2025-03-03 10:00:00'),
    (5302, 1301, 1, 'posture_class',  'completed', '2025-03-05 18:00:00'),
    (5303, 1302, 1, 'posture_class',  'completed', '2025-03-05 18:00:00'),
    (5304, 1303, 1, 'posture_class',  'completed', '2025-03-12 18:00:00'),
    (5305, 1304, 2, 'sports_massage', 'completed', '2025-03-08 14:15:00'),
    (5306, 1305, 2, 'sports_massage', 'completed', '2025-03-22 14:15:00'),
    (5307, 1306, 2, 'dental_checkup', 'completed', '2025-03-17 09:15:00'),
    (5308, 1307, 2, 'dental_checkup', 'completed', '2025-03-24 09:15:00'),
    (5309, 1308, 2, 'dental_hygiene', 'completed', '2025-03-28 15:45:00');
