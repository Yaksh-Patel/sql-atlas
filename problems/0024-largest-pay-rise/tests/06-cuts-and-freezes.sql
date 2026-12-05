-- name: Cuts and unchanged records
-- checks: Cuts and unchanged records are not rises; a rise that follows a cut is measured against the cut salary.
INSERT INTO salary_history VALUES
    (1,  1, '2018-02-05', 60000),
    (2,  1, '2020-05-01', 48000),
    (3,  1, '2022-05-01', 57600),
    (4,  1, '2023-04-01', 60480),
    (5,  2, '2019-08-12', 55000),
    (6,  2, '2021-04-01', 55000),
    (7,  2, '2022-09-01', 52000),
    (8,  3, '2020-01-06', 45000),
    (9,  3, '2020-07-01', 45000),
    (10, 3, '2021-04-01', 46350),
    (11, 4, '2017-03-13', 70000),
    (12, 4, '2019-03-01', 66500);
