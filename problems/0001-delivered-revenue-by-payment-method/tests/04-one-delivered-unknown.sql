-- name: A single delivered order, with no payment method
-- checks: One delivered order with a NULL method gives exactly one 'unknown' row with 1 order.
INSERT INTO orders VALUES
    (1000, 1, 'cancelled', NULL,  12.00, '2023-11-30 23:10:00'),
    (1001, 1, 'delivered', NULL, 899.99, '2023-12-01 00:05:00'),
    (1002, 2, 'cancelled', NULL,  55.00, '2023-12-01 13:00:00');
