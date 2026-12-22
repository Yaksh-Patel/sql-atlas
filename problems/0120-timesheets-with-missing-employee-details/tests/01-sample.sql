-- name: Sample
-- checks: The example data: an unknown number, a blank number, a NULL title, an empty and an all-spaces cost centre, an employee with both missing, and complete records.
INSERT INTO employees VALUES
    (1, 'Maya Okonkwo',      'Structural engineer', 'CC-210'),
    (2, 'Tomasz Wierzbicki', 'Design lead',         'CC-340'),
    (3, 'Priya Raman',       NULL,                  'CC-210'),
    (4, 'Callum Reid',       'CAD technician',      ' '),
    (5, 'Isabel Fonseca',    'Site surveyor',       ''),
    (6, 'Owen Pritchard',    NULL,                  NULL),
    (7, 'Hana Sato',         'Project manager',     'CC-125'),
    (8, 'Rory Mensah',       '',                    'CC-340');

INSERT INTO timesheets VALUES
    (3001, 1,    '2025-09-01', 37.5),
    (3002, 2,    '2025-09-01', 40.0),
    (3003, 3,    '2025-09-01', 37.5),
    (3004, 4,    '2025-09-01', 22.5),
    (3005, 88,   '2025-09-01', 37.5),
    (3006, 5,    '2025-09-01', 35.0),
    (3007, NULL, '2025-09-01', 30.0),
    (3008, 1,    '2025-09-08', 37.5),
    (3009, 6,    '2025-09-08', 41.0),
    (3010, 4,    '2025-09-08', 37.5),
    (3011, 7,    '2025-09-08', 37.5),
    (3012, 2,    '2025-09-08', 15.0);
