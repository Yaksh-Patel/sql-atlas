-- name: Late across month and year ends
-- checks: Days late counts calendar days across a month end, a year end and a leap day, not differences of day-of-month numbers.
INSERT INTO shipments VALUES
    (50200, '2024-01-30', '2024-02-02 10:00:00'),
    (50201, '2024-12-30', '2025-01-02 09:00:00'),
    (50202, '2024-02-28', '2024-03-01 08:00:00'),
    (50203, '2024-06-30', '2024-07-01 06:45:00'),
    (50204, '2024-05-31', '2024-05-31 08:30:00'),
    (50205, '2024-11-30', '2024-11-29 07:10:00');
