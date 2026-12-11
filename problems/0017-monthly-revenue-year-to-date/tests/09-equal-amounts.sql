-- name: Orders of the same amount
-- checks: Two delivered orders of the same amount in one month both count towards its revenue.
INSERT INTO orders VALUES
    (1000, 'delivered', 50.00, '2025-03-03 10:00:00'),
    (1001, 'delivered', 50.00, '2025-03-17 15:30:00'),
    (1002, 'delivered', 50.00, '2025-04-02 09:00:00'),
    (1003, 'delivered', 20.00, '2025-04-20 12:00:00');
