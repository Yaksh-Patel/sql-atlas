-- name: One day of spend
-- checks: Campaigns with a single row each: the seven days hold only that day, so the total is the day's own amount.
INSERT INTO daily_spend VALUES
    (41, '2025-09-03', 260.00),
    (42, '2025-09-05',  44.90),
    (43, '2025-09-08', 515.00);
