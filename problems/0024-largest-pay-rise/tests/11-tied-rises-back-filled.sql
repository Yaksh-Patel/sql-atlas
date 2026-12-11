-- name: A tie with a back-filled record
-- checks: Two rises of exactly 10% tie, and the earlier one (2019) wins even though its record was back-filled later with a higher record_id.
INSERT INTO salary_history VALUES
    (1, 51, '2016-01-04', 40000),
    (2, 51, '2022-04-01', 48400),
    (3, 51, '2019-04-01', 44000);
