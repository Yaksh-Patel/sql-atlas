-- name: Nothing changed
-- checks: Every item has the same total once codes are cleaned, blanks count as 0 and lines are added up, so the result is empty.
INSERT INTO previous_count VALUES
    (1, 'A1', 'GLV-01',  10),
    (2, 'A2', 'GLV-01',  10),
    (3, 'B1', 'MSK-10 ', 30),
    (4, 'B2', 'TNG-50',  NULL),
    (5, 'C1', 'rbd-80',  5);
INSERT INTO latest_count VALUES
    (1, 'A1', 'GLV-01', 20),
    (2, 'B1', 'msk-10', 30),
    (3, 'B2', 'TNG-50', 0),
    (4, 'C1', 'RBD-80', 2),
    (5, 'C2', 'RBD-80', 3);
