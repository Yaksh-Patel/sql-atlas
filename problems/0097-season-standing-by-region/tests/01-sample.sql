-- name: Sample
-- checks: The example from the statement: three regions of different sizes in season 2503, two players tied in eu, two tied at the top of na, and some 2502 ratings that don't belong in the answer.
INSERT INTO players VALUES
    (3001, 'mossfang',   'eu'),
    (3002, 'quillbyte',  'na'),
    (3003, 'emberlark',  'eu'),
    (3004, 'tidewren',   'latam'),
    (3005, 'gravelsnap', 'eu'),
    (3006, 'lumenkit',   'na'),
    (3007, 'brackenjay', 'eu'),
    (3008, 'frostpip',   'latam'),
    (3009, 'cinderowl',  'na'),
    (3010, 'pebbleroot', 'eu'),
    (3011, 'saltmarsh',  'latam'),
    (3012, 'wickerfox',  'na'),
    (3013, 'thornmoth',  'apac');

INSERT INTO season_ratings VALUES
    (2503, 3007, 2210),
    (2502, 3001, 1650),
    (2503, 3003, 1420),
    (2503, 3012, 1190),
    (2503, 3001, 1840),
    (2503, 3004, 1560),
    (2502, 3013, 1500),
    (2503, 3006, 2480),
    (2503, 3010,  960),
    (2502, 3002, 2300),
    (2503, 3011, 1310),
    (2503, 3005, 1420),
    (2503, 3009, 1730),
    (2502, 3009,  900),
    (2503, 3008, 2050),
    (2503, 3002, 2480),
    (2502, 3004, 1700);
