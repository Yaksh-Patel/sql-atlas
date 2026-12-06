-- name: Wide and deep
-- checks: Managers with several direct reports who in turn manage teams three and four levels down: catches multiplied counts and walks that stop early.
INSERT INTO employees VALUES
    (1,  'Augusta Penrose',  NULL, NULL),
    (2,  'Bilal Chaudhry',   1,    NULL),
    (3,  'Carys Morgan',     1,    NULL),
    (4,  'Dario Esposito',   1,    NULL),
    (5,  'Ebba Nyström',     2,    NULL),
    (6,  'Fintan Doyle',     2,    NULL),
    (7,  'Grace Adeyemi',    3,    NULL),
    (8,  'Hugo Lefebvre',    3,    NULL),
    (9,  'Isla McLeod',      3,    NULL),
    (10, 'Jonas Weber',      5,    NULL),
    (11, 'Kaia Sorensen',    5,    NULL),
    (12, 'Leon Abara',       7,    NULL),
    (13, 'Maeve Kearney',    10,   NULL),
    (14, 'Nikhil Joshi',     10,   NULL),
    (15, 'Olwen Rhys',       10,   NULL),
    (16, 'Piers Hartley',    4,    '2023-10-31');
