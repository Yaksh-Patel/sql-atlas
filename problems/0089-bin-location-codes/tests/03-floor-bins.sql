-- name: Floor bins in an aisle
-- checks: Floor bins sit straight in an aisle with no shelf, so their codes go from the aisle to the bin; shelved bins in the same aisle keep their S piece.
INSERT INTO storage_nodes VALUES
    (201, NULL, 'warehouse', 5),
    (202, 201,  'zone',      3),
    (203, 202,  'aisle',     15),
    (204, 203,  'bin',       1),
    (205, 203,  'bin',       2),
    (206, 203,  'shelf',     1),
    (207, 206,  'bin',       3),
    (208, NULL, 'warehouse', 6),
    (209, 208,  'aisle',     4),
    (210, 209,  'bin',       9);
