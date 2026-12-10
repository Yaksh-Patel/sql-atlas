-- name: Codes typed differently
-- checks: Test codes in lower case, mixed case and with spaces at either end match their clean spelling once trimmed and upper-cased; units are identical here, and one result really is missing from the record export.
INSERT INTO lab_export VALUES
    (1, 1402, 'HBA1C', '2025-07-14', 47,  'mmol/mol'),
    (2, 1402, 'CHOL',  '2025-07-14', 5.9, 'mmol/L'),
    (3, 1409, 'TSH',   '2025-07-14', 4.6, 'mU/L'),
    (4, 1409, 'FERR',  '2025-07-14', 31,  'ug/L'),
    (5, 1416, 'VITD',  '2025-07-15', 72,  'nmol/L'),
    (6, 1416, 'B12',   '2025-07-15', 410, 'ng/L'),
    (7, 1423, 'GLU',   '2025-07-15', 4.8, 'mmol/L');
INSERT INTO record_export VALUES
    (1, 1402, ' HbA1c', '2025-07-14', 47,  'mmol/mol'),
    (2, 1402, 'chol  ', '2025-07-14', 5.9, 'mmol/L'),
    (3, 1409, 'Tsh',    '2025-07-14', 4.6, 'mU/L'),
    (4, 1409, ' ferr ', '2025-07-14', 31,  'ug/L'),
    (5, 1416, 'VITD',   '2025-07-15', 72,  'nmol/L'),
    (6, 1416, 'b12',    '2025-07-15', 410, 'ng/L');
