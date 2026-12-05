-- name: Amount versus percentage
-- checks: The rise with the most money is not always the biggest percentage: a promotion on a lower salary can beat a larger rise later.
INSERT INTO salary_history VALUES
    (1,  1, '2015-06-01',  48000),
    (2,  1, '2017-04-01',  60000),
    (3,  1, '2019-04-01',  63000),
    (4,  1, '2021-04-01',  76000),
    (5,  2, '2016-03-07',  95000),
    (6,  2, '2018-04-01',  99750),
    (7,  2, '2020-04-01', 118000),
    (8,  2, '2023-04-01', 140000),
    (9,  3, '2022-08-22',  26500),
    (10, 3, '2023-04-01',  31800),
    (11, 3, '2024-04-01',  34980);
