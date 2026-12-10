-- name: A wrong date or value
-- checks: A result whose date or value differs on one side is a different result, reported once from each side; 5.40 and 5.4 are the same number. One copy of a repeated INR (no unit) is also missing.
INSERT INTO lab_export VALUES
    (1, 1805, 'CHOL', '2025-11-03', 5.40, 'mmol/L'),
    (2, 1805, 'GLU',  '2025-11-03', 5.3,  'mmol/L'),
    (3, 1812, 'TSH',  '2025-11-03', 1.2,  'mU/L'),
    (4, 1819, 'INR',  '2025-11-04', 2.0,  NULL),
    (5, 1819, 'INR',  '2025-11-04', 2.0,  NULL),
    (6, 1826, 'FERR', '2025-11-04', 97,   'ug/L');
INSERT INTO record_export VALUES
    (1, 1805, 'CHOL', '2025-11-03', 5.4,  'mmol/L'),
    (2, 1805, 'GLU',  '2025-11-03', 5.3,  'mmol/L'),
    (3, 1812, 'TSH',  '2025-11-04', 1.2,  'mU/L'),
    (4, 1819, 'INR',  '2025-11-04', 2.0,  NULL),
    (5, 1826, 'FERR', '2025-11-04', 79,   'ug/L');
