-- name: Empty branches
-- checks: An empty zone, an aisle with no shelves and a shelf with no bins are leaves of the tree but not bins, so they get no row.
INSERT INTO storage_nodes VALUES
    (501, NULL, 'warehouse', 9),
    (502, 501,  'zone',      1),
    (503, 501,  'zone',      2),
    (504, 503,  'aisle',     1),
    (505, 503,  'aisle',     2),
    (506, 505,  'shelf',     1),
    (507, 505,  'shelf',     2),
    (508, 507,  'bin',       8),
    (509, NULL, 'warehouse', 1);
