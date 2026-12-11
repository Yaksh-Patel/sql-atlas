-- name: Orders of the same amount
-- checks: Two delivered orders of the same amount with the same method are two orders and both amounts are added.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card',   25.00, '2024-10-01 09:00:00'),
    (1001, 2, 'delivered', 'card',   25.00, '2024-10-01 09:30:00'),
    (1002, 3, 'delivered', 'card',   40.00, '2024-10-02 11:00:00'),
    (1003, 4, 'delivered', NULL,     12.50, '2024-10-02 15:20:00'),
    (1004, 5, 'delivered', NULL,     12.50, '2024-10-03 08:45:00'),
    (1005, 6, 'cancelled', 'paypal', 25.00, '2024-10-03 17:10:00');
