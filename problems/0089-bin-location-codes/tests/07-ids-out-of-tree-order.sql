-- name: Ids out of tree order
-- checks: Bins were added before the shelves and aisles that now hold them, so node ids say nothing about depth; the code still runs warehouse first.
INSERT INTO storage_nodes VALUES
    (601, 640,  'bin',       1),
    (602, 640,  'bin',       2),
    (603, 650,  'bin',       16),
    (620, NULL, 'warehouse', 2),
    (630, 620,  'zone',      5),
    (640, 660,  'shelf',     6),
    (650, 630,  'aisle',     30),
    (660, 630,  'aisle',     31);
