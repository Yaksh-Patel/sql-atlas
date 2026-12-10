-- name: A warehouse with no zones
-- checks: Warehouse 3 has its aisles straight under the warehouse, so its codes have no Z piece; a join that expects a zone above every aisle loses them.
INSERT INTO storage_nodes VALUES
    (101, NULL, 'warehouse', 3),
    (102, 101,  'aisle',     2),
    (103, 102,  'shelf',     1),
    (104, 103,  'bin',       5),
    (105, 103,  'bin',       6),
    (106, 101,  'aisle',     3),
    (107, 106,  'shelf',     2),
    (108, 107,  'bin',       14),
    (109, NULL, 'warehouse', 4),
    (110, 109,  'zone',      1),
    (111, 110,  'aisle',     9),
    (112, 111,  'shelf',     4),
    (113, 112,  'bin',       2);
