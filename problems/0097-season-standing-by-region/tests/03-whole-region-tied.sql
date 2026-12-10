-- name: Whole region tied
-- checks: Every eu player in 2503 finished on 1500, so they all share 0 below and 1 at or below; na has three different ratings.
INSERT INTO players VALUES
    (3201, 'cobblewick', 'eu'),
    (3202, 'fernhollow', 'eu'),
    (3203, 'pikestaff',  'eu'),
    (3204, 'nettlebrook','eu'),
    (3205, 'larchmere',  'na'),
    (3206, 'brineclaw',  'na'),
    (3207, 'willowisp',  'na');

INSERT INTO season_ratings VALUES
    (2503, 3203, 1500),
    (2503, 3206, 1880),
    (2503, 3201, 1500),
    (2503, 3205, 1020),
    (2503, 3204, 1500),
    (2503, 3207, 2340),
    (2503, 3202, 1500);
