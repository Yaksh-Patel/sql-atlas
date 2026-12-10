-- name: Tests without a unit
-- checks: A NULL unit on both sides is a match, as in any set operation; only the one INR whose value differs is reported (both ways). A join on unit = unit would report every INR as missing.
INSERT INTO lab_export VALUES
    (1, 1203, 'INR',  '2025-05-12', 2.2, NULL),
    (2, 1203, 'GLU',  '2025-05-12', 5.6, 'mmol/L'),
    (3, 1210, 'INR',  '2025-05-12', 3.1, NULL),
    (4, 1218, 'INR',  '2025-05-13', 1.9, NULL),
    (5, 1218, 'CHOL', '2025-05-13', 4.4, 'mmol/L'),
    (6, 1225, 'INR',  '2025-05-13', 2.8, NULL);
INSERT INTO record_export VALUES
    (1, 1203, 'INR',  '2025-05-12', 2.2, NULL),
    (2, 1203, 'GLU',  '2025-05-12', 5.6, 'mmol/L'),
    (3, 1210, 'INR',  '2025-05-12', 3.1, NULL),
    (4, 1218, 'INR',  '2025-05-13', 1.9, NULL),
    (5, 1218, 'CHOL', '2025-05-13', 4.4, 'mmol/L'),
    (6, 1225, 'INR',  '2025-05-13', 2.3, NULL);
