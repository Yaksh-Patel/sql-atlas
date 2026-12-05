-- name: One play, and a play of zero seconds
-- checks: A genre with a single play (both percentiles equal it), a known duration of 0 that still counts, and a two-play genre.
INSERT INTO titles VALUES
    (570, 'Small Orbit',  'animation'),
    (571, 'Kite Season',  'comedy'),
    (572, 'Salt Moth',    'sci_fi');

INSERT INTO plays VALUES
    (80, 1, 570, 2730),
    (81, 2, 571, 0),
    (82, 3, 571, 1259),
    (83, 4, 571, 1300),
    (84, 5, 572, 0),
    (85, 6, 572, 4321);
