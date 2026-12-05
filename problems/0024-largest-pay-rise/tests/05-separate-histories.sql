-- name: Separate histories
-- checks: Each person's history stands alone: a starting salary is never a rise from someone else's last salary, and one-record people are left out.
INSERT INTO salary_history VALUES
    (1, 1, '2022-01-10', 48000),
    (2, 1, '2023-04-01', 50400),
    (3, 2, '2023-07-03', 92000),
    (4, 3, '2021-03-01', 41000),
    (5, 3, '2022-04-01', 43050),
    (6, 4, '2024-11-18', 60000),
    (7, 5, '2019-06-03', 72000),
    (8, 5, '2021-04-01', 75600),
    (9, 5, '2023-04-01', 79380);
