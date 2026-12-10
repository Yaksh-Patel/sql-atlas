-- name: Orphaned chains
-- checks: Bins under a deleted shelf, a deleted aisle and a deleted warehouse are all orphaned and left out; a walk up from each bin that stops at the first missing parent keeps them with a partial code.
INSERT INTO storage_nodes VALUES
    (301, NULL, 'warehouse', 7),
    (302, 301,  'zone',      1),
    (303, 302,  'aisle',     5),
    (304, 303,  'shelf',     2),
    (305, 304,  'bin',       10),
    (306, 390,  'bin',       11),
    (307, 391,  'shelf',     3),
    (308, 307,  'bin',       12),
    (309, 307,  'bin',       13),
    (310, 392,  'zone',      2),
    (311, 310,  'aisle',     6),
    (312, 311,  'shelf',     1),
    (313, 312,  'bin',       1),
    (314, 303,  'bin',       20);
