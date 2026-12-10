-- name: Sample
-- checks: The example from the statement: codes and units typed differently, an INR with no unit and a B12 with no value on both sides, a repeat test missing one copy, an extra copy in the record export, a value typed wrongly, and a result on one side only in each direction.
INSERT INTO lab_export VALUES
    (1,  1004, 'HBA1C', '2025-03-03', 41,   'mmol/mol'),
    (2,  1004, 'CHOL',  '2025-03-03', 5.4,  'mmol/L'),
    (3,  1011, 'INR',   '2025-03-03', 2.4,  NULL),
    (4,  1011, 'INR',   '2025-03-03', 2.6,  NULL),
    (5,  1017, 'GLU',   '2025-03-03', 6.1,  'mmol/L'),
    (6,  1017, 'GLU',   '2025-03-03', 6.1,  'mmol/L'),
    (7,  1023, 'FERR',  '2025-03-04', 85,   'ug/L'),
    (8,  1023, 'VITD',  '2025-03-04', 48,   'nmol/L'),
    (9,  1030, 'TSH',   '2025-03-04', 2.1,  'mU/L'),
    (10, 1030, 'B12',   '2025-03-04', NULL, 'ng/L'),
    (11, 1036, 'CHOL',  '2025-03-04', 4.9,  'mmol/L'),
    (12, 1041, 'HBA1C', '2025-03-05', 52,   'mmol/mol');
INSERT INTO record_export VALUES
    (1,  1004, 'hba1c', '2025-03-03', 41,   'MMOL/MOL'),
    (2,  1004, ' chol', '2025-03-03', 5.40, ' MMOL/L'),
    (3,  1011, 'inr',   '2025-03-03', 2.4,  NULL),
    (4,  1011, 'inr ',  '2025-03-03', 2.6,  NULL),
    (5,  1017, 'glu',   '2025-03-03', 6.1,  'MMOL/L'),
    (6,  1023, 'ferr',  '2025-03-04', 85,   'UG/L'),
    (7,  1023, 'vitd',  '2025-03-04', 84,   'NMOL/L'),
    (8,  1030, 'tsh',   '2025-03-04', 2.1,  'MU/L '),
    (9,  1030, 'b12',   '2025-03-04', NULL, 'NG/L'),
    (10, 1036, 'chol',  '2025-03-04', 4.9,  'MMOL/L'),
    (11, 1036, 'chol',  '2025-03-04', 4.9,  'MMOL/L'),
    (12, 1048, 'glu',   '2025-03-05', 5.2,  'MMOL/L');
