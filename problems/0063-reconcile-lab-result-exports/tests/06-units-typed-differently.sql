-- name: Units typed differently
-- checks: Units in another case or with stray spaces match once trimmed and upper-cased, and the output shows them cleaned; the codes are identical here, and one result really is missing from the lab export.
INSERT INTO lab_export VALUES
    (1, 1504, 'GLU',   '2025-08-04', 6.4, 'mmol/L'),
    (2, 1504, 'HBA1C', '2025-08-04', 44,  'mmol/mol'),
    (3, 1511, 'FERR',  '2025-08-04', 260, 'ug/L'),
    (4, 1511, 'TSH',   '2025-08-05', 0.9, 'mU/L'),
    (5, 1517, 'VITD',  '2025-08-05', 55,  'nmol/L');
INSERT INTO record_export VALUES
    (1, 1504, 'GLU',   '2025-08-04', 6.4, ' MMOL/L'),
    (2, 1504, 'HBA1C', '2025-08-04', 44,  'MMOL/MOL '),
    (3, 1511, 'FERR',  '2025-08-04', 260, 'Ug/L'),
    (4, 1511, 'TSH',   '2025-08-05', 0.9, 'MU/L'),
    (5, 1517, 'VITD',  '2025-08-05', 55,  'nmol/L'),
    (6, 1524, 'CHOL',  '2025-08-05', 3.8, ' mmol/l ');
