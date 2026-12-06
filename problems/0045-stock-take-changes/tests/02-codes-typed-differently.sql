-- name: Codes typed differently
-- checks: Codes that differ only in letter case or in spaces at either end are one item, on both counts and between two lines of the same count; the code is reported trimmed and in capitals.
INSERT INTO previous_count VALUES
    (1, 'A1', 'GLV-01',   10),
    (2, 'A1', 'GLV-02 ',  18),
    (3, 'A2', '  MSK-10', 40),
    (4, 'B1', 'Drs-31',   25),
    (5, 'B2', 'swb-20',   12);
INSERT INTO latest_count VALUES
    (1, 'A1', ' glv-01',  8),
    (2, 'A1', 'GLV-02',   18),
    (3, 'A2', 'MSK-10  ', 40),
    (4, 'B1', 'DRS-31',   25),
    (5, 'B2', 'SWB-20 ',  9),
    (6, 'B3', 'swb-20',   3),
    (7, 'C1', 'ice-70 ',  6);
