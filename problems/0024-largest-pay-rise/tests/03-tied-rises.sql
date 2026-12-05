-- name: Tied rises
-- checks: Two rises with exactly the same percentage: only the earlier one is returned, even though the later one is more money.
INSERT INTO salary_history VALUES
    (1,  1, '2015-10-05', 40000),
    (2,  1, '2017-04-01', 44000),
    (3,  1, '2019-04-01', 48400),
    (4,  1, '2021-04-01', 50820),
    (5,  2, '2016-01-11', 64000),
    (6,  2, '2018-04-01', 72000),
    (7,  2, '2020-04-01', 75600),
    (8,  2, '2022-04-01', 85050),
    (9,  3, '2020-02-03', 50000),
    (10, 3, '2021-04-01', 52500);
