-- name: A single payment
-- checks: One viewer with one payment: the data ends in the cohort month itself, so month 0 is 100.0 and months 1 to 3 are NULL.
INSERT INTO subscriptions VALUES
    (901, 81, 'premium', '2025-06-04 20:00:00');
INSERT INTO payments VALUES
    (9801, 901, '2025-06-18 20:00:00', 1599);
