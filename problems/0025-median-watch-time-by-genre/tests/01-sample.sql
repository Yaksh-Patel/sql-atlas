-- name: Sample
-- checks: The example from the statement: an even number of known plays in drama, unknown durations, a viewer with two plays of one title, and a genre nobody has played.
INSERT INTO titles VALUES
    (500, 'The Salt Roads',  'drama'),
    (501, 'Glass Harbour',   'drama'),
    (502, 'Paper Moons',     'comedy'),
    (503, 'Hollow Creek',    'thriller'),
    (504, 'Night Market',    'documentary'),
    (505, 'Copper and Bone', 'thriller'),
    (506, 'The Quiet Orbit', 'sci_fi'),
    (507, 'Tidewater',       'documentary'),
    (508, 'Small Hours',     'comedy');

INSERT INTO plays VALUES
    (1,  1, 502, 1500),
    (2,  6, 503, 45),
    (3,  4, 500, 5400),
    (4,  2, 504, 3300),
    (5,  3, 508, 1620),
    (6,  5, 507, NULL),
    (7,  2, 501, 1200),
    (8,  4, 505, 4800),
    (9,  5, 502, 300),
    (10, 7, 507, 2950),
    (11, 2, 501, 3000),
    (12, 3, 508, 2700),
    (13, 3, 504, 610),
    (14, 6, 500, 6100),
    (15, 1, 505, 5100),
    (16, 1, 501, NULL),
    (17, 7, 502, 1500);
