-- name: Two-player regions
-- checks: Four regions of two players each: one higher than the other, or the two tied, so the shares are 0 and 1, 0.5 and 1, or 0 and 1 for both.
INSERT INTO players VALUES
    (3401, 'flintlock',  'eu'),
    (3402, 'rookery',    'eu'),
    (3403, 'pipistrel',  'na'),
    (3404, 'duskmoor',   'na'),
    (3405, 'heronsgate', 'latam'),
    (3406, 'cragmoss',   'latam'),
    (3407, 'tidepool',   'apac'),
    (3408, 'emberwick',  'apac');

INSERT INTO season_ratings VALUES
    (2503, 3402, 1760),
    (2503, 3408, 2900),
    (2503, 3403, 1300),
    (2503, 3401, 1240),
    (2503, 3406,  450),
    (2503, 3404, 1300),
    (2503, 3405,  450),
    (2503, 3407, 3000);
