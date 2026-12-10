-- name: The month after the last payment
-- checks: Churn lands in the calendar month after the last payment, whether that payment was on the 1st or the 31st; a subscriber whose last payment is in the last month of the data has not churned, and one who stopped the month before churns in the last month.
INSERT INTO subscriptions VALUES
    (300, 31, 'standard', '2024-12-20 00:00:00'),
    (301, 32, 'basic', '2025-01-31 23:59:00'),
    (302, 33, 'premium', '2025-01-02 06:30:00'),
    (303, 34, 'basic', '2025-02-10 14:05:00'),
    (304, 35, 'standard', '2025-05-01 08:00:00');

INSERT INTO payments VALUES
    (9202, 303, '2025-02-10 14:05:00', 599),
    (9201, 302, '2025-03-15 06:30:00', 1599),
    (9209, 303, '2025-04-10 14:05:00', 599),
    (9211, 300, '2025-01-01 00:00:00', 1099),
    (9204, 302, '2025-02-15 06:30:00', 1599),
    (9205, 302, '2025-05-15 06:30:00', 1599),
    (9213, 301, '2025-02-28 23:59:00', 599),
    (9206, 300, '2025-03-01 00:00:00', 1099),
    (9210, 301, '2025-01-31 23:59:00', 599),
    (9212, 300, '2025-02-01 00:00:00', 1099),
    (9208, 303, '2025-03-10 14:05:00', 599),
    (9200, 302, '2025-01-15 06:30:00', 1599),
    (9207, 302, '2025-04-15 06:30:00', 1599),
    (9203, 304, '2025-05-31 08:00:00', 1099);
