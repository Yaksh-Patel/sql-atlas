-- name: Odd totals
-- checks: Genres with an odd number of plays, where the median is the single middle play; averaging the plays at n / 2 and n / 2 + 1 moves it.
INSERT INTO watch_time_histogram VALUES
    ('documentary',  20, 2),
    ('documentary',  45, 1),
    ('documentary',  95, 2),
    ('animation',    11, 1500),
    ('animation',    24, 1),
    ('animation',    37, 1500),
    ('thriller',     30, 3),
    ('thriller',     31, 1),
    ('thriller',     58, 3),
    ('thriller',     87, 2);
