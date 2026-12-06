-- name: Routes tied on hours
-- checks: Equal hours go to the route with fewer legs; equal hours and legs go to the smaller depot ids compared as numbers, so 1 > 2 > 7 beats 1 > 10 > 7 and 1 > 9 > 12 beats 1 > 11 > 12.
INSERT INTO trunk_links VALUES
    (1, 2, 1.5),
    (2, 7, 2.0),
    (1, 10, 2.0),
    (10, 7, 1.5),
    (1, 3, 1.0),
    (3, 4, 2.0),
    (1, 4, 3.0),
    (1, 9, 1.0),
    (9, 12, 1.0),
    (1, 11, 0.5),
    (11, 12, 1.5);
