-- name: First and last orders mid-month
-- checks: The month range runs from the first order's month to the last order's month, even when the last order falls earlier in its month than the first did; month edges are exact.
INSERT INTO orders VALUES
    (1000, 'delivered',  75.00, '2024-01-28 14:00:00'),
    (1001, 'delivered',  52.20, '2024-02-29 23:59:59'),
    (1002, 'delivered', 130.00, '2024-03-01 00:00:00'),
    (1003, 'delivered',  18.40, '2024-03-28 10:30:00'),
    (1004, 'delivered',  66.00, '2024-04-02 09:00:00');
