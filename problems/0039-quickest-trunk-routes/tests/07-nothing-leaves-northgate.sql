-- name: Nothing leaves Northgate
-- checks: Every link touching Northgate runs into it, so no depot is reachable and the answer is empty.
INSERT INTO trunk_links VALUES
    (2, 1, 2.0),
    (3, 1, 1.5),
    (2, 3, 1.0),
    (3, 4, 2.5),
    (4, 2, 3.0);
