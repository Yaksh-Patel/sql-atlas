-- name: Missing from the lab export only
-- checks: Every gap here is in the lab export (results the record system has and the lab export lacks), so checking only lab-minus-record finds nothing.
INSERT INTO lab_export VALUES
    (1, 1601, 'CHOL', '2025-09-01', 5.1, 'mmol/L'),
    (2, 1608, 'TSH',  '2025-09-01', 2.5, 'mU/L'),
    (3, 1615, 'GLU',  '2025-09-02', 5.0, 'mmol/L');
INSERT INTO record_export VALUES
    (1, 1601, 'CHOL', '2025-09-01', 5.1, 'mmol/L'),
    (2, 1608, 'TSH',  '2025-09-01', 2.5, 'mU/L'),
    (3, 1608, 'FERR', '2025-09-01', 64,  'ug/L'),
    (4, 1615, 'GLU',  '2025-09-02', 5.0, 'mmol/L'),
    (5, 1615, 'GLU',  '2025-09-02', 5.0, 'mmol/L'),
    (6, 1622, 'B12',  '2025-09-02', 295, 'ng/L');
