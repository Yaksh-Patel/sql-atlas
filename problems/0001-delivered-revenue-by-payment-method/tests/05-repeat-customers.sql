-- name: Repeat customers
-- checks: The count is of orders, not customers: one customer can have many delivered orders with the same method.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card',   19.99, '2024-07-01 10:00:00'),
    (1001, 1, 'delivered', 'card',    5.01, '2024-07-02 10:00:00'),
    (1002, 1, 'delivered', 'card',   12.50, '2024-07-03 10:00:00'),
    (1003, 1, 'delivered', 'card',    7.50, '2024-07-04 10:00:00'),
    (1004, 2, 'delivered', 'paypal', 30.10, '2024-07-04 12:00:00'),
    (1005, 2, 'delivered', 'paypal', 30.20, '2024-07-05 12:00:00'),
    (1006, 3, 'delivered', 'paypal',  2.50, '2024-07-06 08:30:00');
