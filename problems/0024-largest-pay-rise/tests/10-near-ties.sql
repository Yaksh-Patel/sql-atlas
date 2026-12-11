-- name: Near ties
-- checks: Two rises that both round to 10.00 are not an exact tie: the one with the higher exact percentage is returned, even though it is the later one.
INSERT INTO salary_history VALUES
    (1, 41, '2019-04-01', 50000),
    (2, 41, '2021-04-01', 55001),
    (3, 41, '2023-04-01', 60503),
    (4, 42, '2020-01-01', 30000),
    (5, 42, '2022-01-01', 33000);
