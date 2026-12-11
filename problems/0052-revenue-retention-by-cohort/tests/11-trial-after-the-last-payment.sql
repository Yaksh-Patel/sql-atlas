-- name: A trial started after the last payment
-- checks: The last month of data is the month of the latest payment: a subscription started later and not yet charged doesn't extend it.
INSERT INTO subscriptions VALUES
    (201, 21, 'basic',    '2025-01-06 09:00:00'),
    (202, 22, 'standard', '2025-02-11 20:30:00'),
    (203, 23, 'premium',  '2025-03-20 18:45:00');
INSERT INTO payments VALUES
    (9101, 201, '2025-01-06 09:00:00',  599),
    (9102, 201, '2025-02-06 09:00:00',  599),
    (9103, 202, '2025-02-11 20:30:00', 1099);
