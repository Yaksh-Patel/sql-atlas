-- name: Several missing payment methods
-- checks: Delivered orders with a NULL payment method are counted and summed under 'unknown'; undelivered ones are not.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', NULL,    10.00, '2024-05-01 08:00:00'),
    (1001, 2, 'delivered', NULL,    15.50, '2024-05-01 09:30:00'),
    (1002, 3, 'delivered', 'card',  40.00, '2024-05-02 14:10:00'),
    (1003, 4, 'cancelled', NULL,    99.00, '2024-05-03 18:45:00'),
    (1004, 5, 'delivered', NULL,     4.50, '2024-05-04 07:20:00'),
    (1005, 6, 'shipped',   NULL,    30.00, '2024-05-05 21:05:00');
