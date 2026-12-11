-- name: Two values for one test on one day
-- checks: A patient has two INR values on one day in the lab export and only the second in the record export: just the first is missing. 5.44 and 5.4 are different values.
INSERT INTO lab_export VALUES
    (1, 1901, 'INR', '2025-11-17', 2.4,  NULL),
    (2, 1901, 'INR', '2025-11-17', 2.6,  NULL),
    (3, 1908, 'GLU', '2025-11-17', 5.44, 'mmol/L'),
    (4, 1915, 'TSH', '2025-11-18', 1.8,  'mU/L');
INSERT INTO record_export VALUES
    (1, 1901, 'inr', '2025-11-17', 2.6,  NULL),
    (2, 1908, 'glu', '2025-11-17', 5.4,  'MMOL/L'),
    (3, 1915, 'tsh', '2025-11-18', 1.8,  'MU/L');
