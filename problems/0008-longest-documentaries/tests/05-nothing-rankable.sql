-- name: No documentary in range has a runtime
-- checks: When every documentary in the year range has a NULL runtime, the answer is empty.
INSERT INTO titles VALUES
    (900, 'Coastline Unknown',     'documentary', 2016, NULL),
    (901, 'The Lighthouse Clerk',  'documentary', 2018, NULL),
    (902, 'Fen Tiger',             'documentary', 2012, 124),
    (903, 'Signal Box',            'documentary', 2022, 131),
    (904, 'Apple Day',             'comedy',      2017,  98),
    (905, 'Cold Front',            'thriller',    2019, 115);
