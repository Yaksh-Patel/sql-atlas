-- name: Small rises
-- checks: Rises under 2%: in integer arithmetic they collapse to 0 or 1 and can no longer be told apart.
INSERT INTO salary_history VALUES
    (1, 1, '2018-01-08', 120000),
    (2, 1, '2019-04-01', 121800),
    (3, 1, '2020-04-01', 124000),
    (4, 1, '2021-04-01', 124930),
    (5, 2, '2016-05-16',  88000),
    (6, 2, '2018-04-01',  88660),
    (7, 2, '2020-04-01',  89500),
    (8, 3, '2021-02-01',  33000),
    (9, 3, '2022-04-01',  33330);
