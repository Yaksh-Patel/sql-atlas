-- name: Even number of plays
-- checks: Genres with two and four known plays, where the median falls between the two middle values; one median lands exactly on a half-hundredth of a minute.
INSERT INTO titles VALUES
    (500, 'Lantern Row',     'drama'),
    (510, 'The Kite Year',   'comedy'),
    (511, 'Moth and Signal', 'comedy');

INSERT INTO plays VALUES
    (21, 1, 500, 1502),
    (22, 2, 500, 1501),
    (23, 3, 510, 3000),
    (24, 4, 511, 600),
    (25, 5, 510, 1800),
    (26, 6, 511, 900);
