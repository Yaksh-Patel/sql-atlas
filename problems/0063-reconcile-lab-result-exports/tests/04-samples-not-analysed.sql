-- name: Samples that couldn't be analysed
-- checks: A NULL value matches a NULL value in the same result, but a NULL against a number is a difference: that result is reported once each way, with its NULL value kept.
INSERT INTO lab_export VALUES
    (1, 1301, 'B12',  '2025-06-02', NULL, 'ng/L'),
    (2, 1301, 'FERR', '2025-06-02', 140,  'ug/L'),
    (3, 1306, 'VITD', '2025-06-02', NULL, 'nmol/L'),
    (4, 1306, 'TSH',  '2025-06-02', 1.7,  'mU/L'),
    (5, 1312, 'GLU',  '2025-06-03', NULL, 'mmol/L'),
    (6, 1319, 'INR',  '2025-06-03', NULL, NULL);
INSERT INTO record_export VALUES
    (1, 1301, 'B12',  '2025-06-02', NULL, 'ng/L'),
    (2, 1301, 'FERR', '2025-06-02', 140,  'ug/L'),
    (3, 1306, 'VITD', '2025-06-02', 39,   'nmol/L'),
    (4, 1306, 'TSH',  '2025-06-02', 1.7,  'mU/L'),
    (5, 1312, 'GLU',  '2025-06-03', NULL, 'mmol/L'),
    (6, 1319, 'INR',  '2025-06-03', NULL, NULL);
