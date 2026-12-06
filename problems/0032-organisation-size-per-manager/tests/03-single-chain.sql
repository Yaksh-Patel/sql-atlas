-- name: One long chain
-- checks: Seven people in a single line of command: totals and levels must reach all the way down, not stop after one or two levels, and the manager is not counted.
INSERT INTO employees VALUES
    (14, 'Wren Castellano',  13,   NULL),
    (13, 'Idris Akande',     12,   NULL),
    (12, 'Matilda Grove',    11,   NULL),
    (11, 'Soren Vestergaard', 10,  NULL),
    (10, 'Lucia Ferrante',   9,    NULL),
    (9,  'Aurelio Banks',    8,    NULL),
    (8,  'Philippa Marsh',   NULL, NULL);
