-- name: One viewer, many plays
-- checks: One viewer plays thrillers four times in short bursts: every play counts on its own, not the viewer's total.
INSERT INTO titles VALUES
    (520, 'Winter Signal', 'thriller'),
    (521, 'Orchard Lane',  'thriller'),
    (530, 'Copper Tide',   'documentary');

INSERT INTO plays VALUES
    (40, 1, 520, 700),
    (41, 1, 520, 600),
    (42, 2, 521, 3000),
    (43, 1, 520, 900),
    (44, 3, 521, 1000),
    (45, 1, 521, 800),
    (46, 2, 530, 2400),
    (47, 2, 530, 2600),
    (48, 4, 530, 5200);
