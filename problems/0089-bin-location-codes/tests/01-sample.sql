-- name: Sample
-- checks: The example from the statement: a warehouse with zones and one without, a floor bin, an empty shelf, and a shelf whose aisle was deleted.
INSERT INTO storage_nodes VALUES
    (1,  NULL, 'warehouse', 1),
    (2,  1,    'zone',      1),
    (3,  1,    'zone',      2),
    (4,  3,    'aisle',     7),
    (5,  4,    'shelf',     3),
    (6,  5,    'bin',       12),
    (7,  5,    'bin',       4),
    (8,  4,    'shelf',     4),
    (9,  2,    'aisle',     1),
    (10, 9,    'bin',       1),
    (11, 9,    'shelf',     1),
    (12, 11,   'bin',       20),
    (13, NULL, 'warehouse', 2),
    (14, 13,   'aisle',     11),
    (15, 14,   'shelf',     2),
    (16, 15,   'bin',       3),
    (17, 15,   'bin',       31),
    (18, 40,   'shelf',     5),
    (19, 18,   'bin',       8);
