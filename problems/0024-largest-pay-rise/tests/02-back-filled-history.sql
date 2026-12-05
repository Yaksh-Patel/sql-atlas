-- name: Back-filled history
-- checks: Records loaded late have higher ids than later-dated ones; changes must follow effective_on, not record_id.
INSERT INTO salary_history VALUES
    (1,  7, '2018-01-15', 40000),
    (2,  7, '2022-04-01', 52000),
    (3,  7, '2023-04-01', 53500),
    (4,  8, '2020-09-01', 70000),
    (5,  8, '2021-09-01', 73500),
    (6,  8, '2024-09-01', 76000),
    (7,  9, '2019-05-01', 33000),
    (8,  9, '2021-05-01', 36300),
    (9,  7, '2019-04-01', 44000),
    (10, 7, '2020-04-01', 50000),
    (11, 8, '2023-03-01', 80000);
