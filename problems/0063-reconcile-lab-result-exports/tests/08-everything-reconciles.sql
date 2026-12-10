-- name: Everything reconciles
-- checks: Messy codes and units, NULL units and values, repeats and lines in a different order all match up, so the answer is empty.
INSERT INTO lab_export VALUES
    (1, 1703, 'INR',   '2025-10-06', 2.5,  NULL),
    (2, 1703, 'INR',   '2025-10-06', 2.5,  NULL),
    (3, 1710, 'GLU',   '2025-10-06', 8.2,  'mmol/L'),
    (4, 1710, 'HBA1C', '2025-10-06', 61,   'mmol/mol'),
    (5, 1716, 'B12',   '2025-10-07', NULL, 'ng/L'),
    (6, 1716, 'VITD',  '2025-10-07', 33,   'nmol/L');
INSERT INTO record_export VALUES
    (1, 1716, ' vitd', '2025-10-07', 33.0, 'NMOL/L'),
    (2, 1716, 'b12 ',  '2025-10-07', NULL, ' NG/L'),
    (3, 1710, 'hba1c', '2025-10-06', 61,   'MMOL/MOL'),
    (4, 1710, 'Glu',   '2025-10-06', 8.20, 'MMOL/L '),
    (5, 1703, 'inr',   '2025-10-06', 2.5,  NULL),
    (6, 1703, ' INR',  '2025-10-06', 2.5,  NULL);
