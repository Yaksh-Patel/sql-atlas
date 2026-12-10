-- name: Repeat tests on the same day
-- checks: Duplicates count copy by copy: a result on 3 lab lines and 1 record line is missing twice from the record export (2 identical rows), one on 2 record lines and none in the lab export is missing twice from the lab export, and 2 copies on each side reconcile.
INSERT INTO lab_export VALUES
    (1, 1102, 'GLU',   '2025-04-07', 7.8, 'mmol/L'),
    (2, 1102, 'GLU',   '2025-04-07', 7.8, 'mmol/L'),
    (3, 1102, 'GLU',   '2025-04-07', 7.8, 'mmol/L'),
    (4, 1102, 'HBA1C', '2025-04-07', 58,  'mmol/mol'),
    (5, 1115, 'TSH',   '2025-04-07', 3.4, 'mU/L'),
    (6, 1115, 'TSH',   '2025-04-07', 3.4, 'mU/L'),
    (7, 1120, 'FERR',  '2025-04-08', 22,  'ug/L'),
    (8, 1127, 'CHOL',  '2025-04-08', 6.3, 'mmol/L'),
    (9, 1127, 'CHOL',  '2025-04-08', 6.3, 'mmol/L');
INSERT INTO record_export VALUES
    (1, 1102, 'GLU',   '2025-04-07', 7.8, 'mmol/L'),
    (2, 1102, 'HBA1C', '2025-04-07', 58,  'mmol/mol'),
    (3, 1115, 'TSH',   '2025-04-07', 3.4, 'mU/L'),
    (4, 1115, 'TSH',   '2025-04-07', 3.4, 'mU/L'),
    (5, 1120, 'FERR',  '2025-04-08', 22,  'ug/L'),
    (6, 1131, 'VITD',  '2025-04-08', 61,  'nmol/L'),
    (7, 1131, 'VITD',  '2025-04-08', 61,  'nmol/L'),
    (8, 1127, 'CHOL',  '2025-04-08', 6.3, 'mmol/L');
