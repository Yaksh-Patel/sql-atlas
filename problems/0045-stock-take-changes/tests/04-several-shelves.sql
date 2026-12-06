-- name: Items on several shelves
-- checks: An item's quantity is the total of all its lines: the same total split differently or moved to another shelf is unchanged, and each changed item gives one row.
INSERT INTO previous_count VALUES
    (1, 'A1', 'DRS-31', 30),
    (2, 'B4', 'DRS-31', 30),
    (3, 'C2', 'DRS-31', 10),
    (4, 'A2', 'GLV-02', 50),
    (5, 'A3', 'MSK-10', 25),
    (6, 'A4', 'MSK-10', 25),
    (7, 'B1', 'SWB-20', 100);
INSERT INTO latest_count VALUES
    (1, 'A1', 'DRS-31', 45),
    (2, 'B4', 'DRS-31', 25),
    (3, 'D2', 'GLV-02', 50),
    (4, 'A3', 'MSK-10', 25),
    (5, 'A4', 'MSK-10', 20),
    (6, 'B1', 'SWB-20', 60),
    (7, 'B2', 'SWB-20', 60);
