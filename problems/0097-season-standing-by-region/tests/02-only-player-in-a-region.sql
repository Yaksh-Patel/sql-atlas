-- name: Only player in a region
-- checks: apac has a single rated player in 2503 (more of them played in 2502): their share below is 0 and their share at or below is 1, not a division-by-zero error.
INSERT INTO players VALUES
    (3101, 'reedcall',   'apac'),
    (3102, 'ashgrove',   'apac'),
    (3103, 'kelpie',     'apac'),
    (3104, 'dunlin',     'eu'),
    (3105, 'marrowbone', 'eu'),
    (3106, 'sleetpaw',   'eu'),
    (3107, 'hollowell',  'na'),
    (3108, 'gorsefinch', 'na');

INSERT INTO season_ratings VALUES
    (2503, 3105, 1980),
    (2502, 3102, 2150),
    (2503, 3101, 1210),
    (2503, 3108,  640),
    (2502, 3103,  870),
    (2503, 3104, 1450),
    (2503, 3107, 2600),
    (2503, 3106,  720);
