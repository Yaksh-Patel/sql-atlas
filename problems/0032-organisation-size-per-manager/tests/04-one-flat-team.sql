-- name: One flat team
-- checks: A manager with six direct reports and nobody deeper: total equals direct reports and the organisation is one level deep.
INSERT INTO employees VALUES
    (1, 'Obadiah Fenwick', NULL, NULL),
    (2, 'Clara Moreau',    1,    NULL),
    (3, 'Jasper Nkemelu',  1,    NULL),
    (4, 'Talia Brook',     1,    NULL),
    (5, 'Emeka Obi',       1,    NULL),
    (6, 'Signe Halvorsen', 1,    NULL),
    (7, 'Rupert Ashdown',  1,    NULL);
