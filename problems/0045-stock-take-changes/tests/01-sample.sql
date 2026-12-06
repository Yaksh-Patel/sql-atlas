-- name: Sample
-- checks: The example from the statement.
INSERT INTO previous_count VALUES
    (1,  'A1', 'GLV-01', 12),
    (2,  'A1', 'GLV-02', 20),
    (3,  'A2', 'MSK-10', 35),
    (4,  'A3', 'SWB-20', 8),
    (5,  'B1', 'DRS-31', 40),
    (6,  'B2', 'DRS-31', 15),
    (7,  'B3', 'TNG-50', NULL),
    (8,  'C1', 'ICE-70', 6),
    (9,  'C2', 'RBD-80', 10),
    (10, 'C3', 'TAP-81', 4),
    (11, 'C4', 'BIB-60', 30);
INSERT INTO latest_count VALUES
    (1,  'A1', 'GLV-01', 12),
    (2,  'A1', 'glv-02 ', 14),
    (3,  'A2', ' MSK-10', 35),
    (4,  'B1', 'DRS-31', 55),
    (5,  'B3', 'TNG-50', 0),
    (6,  'C1', 'ICE-70', NULL),
    (7,  'C2', 'RBD-80', 10),
    (8,  'C3', 'TAP-81', 4),
    (9,  'C3', 'TAP-81', 5),
    (10, 'C4', 'bib-60', 30),
    (11, 'D1', 'SPC-90', 24);
