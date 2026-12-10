-- name: Ties at the top and the bottom
-- checks: A latam field with two players tied for the lowest rating and two tied for the highest, plus 2504 ratings for the same players and for a player not rated in 2503.
INSERT INTO players VALUES
    (3301, 'quartzling', 'latam'),
    (3302, 'mirefox',    'latam'),
    (3303, 'sundew',     'latam'),
    (3304, 'oxbow',      'latam'),
    (3305, 'galecrest',  'latam'),
    (3306, 'tallowmoth', 'latam');

INSERT INTO season_ratings VALUES
    (2503, 3301, 2000),
    (2504, 3301, 2150),
    (2503, 3302, 1000),
    (2503, 3303, 1500),
    (2504, 3306,  880),
    (2503, 3304, 2000),
    (2504, 3303, 1490),
    (2503, 3305, 1000);
