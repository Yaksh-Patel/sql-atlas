-- name: No rises at all
-- checks: Starting salaries only, a cut and an unchanged record: nobody has had a rise, so the result is empty.
INSERT INTO salary_history VALUES
    (1, 1, '2024-02-05', 40000),
    (2, 2, '2023-09-18', 52000),
    (3, 3, '2020-11-02', 80000),
    (4, 3, '2022-04-01', 76000),
    (5, 4, '2021-01-04', 35000),
    (6, 4, '2022-04-01', 35000);
