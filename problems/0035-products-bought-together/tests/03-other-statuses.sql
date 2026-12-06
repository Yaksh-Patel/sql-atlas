-- name: Orders that weren't delivered
-- checks: Pending, shipped, cancelled and returned orders are ignored completely: their pairs, their product counts and the total.
INSERT INTO orders VALUES
    (3001, 21, 'delivered'),
    (3002, 22, 'delivered'),
    (3003, 23, 'delivered'),
    (3004, 24, 'delivered'),
    (3005, 25, 'pending'),
    (3006, 26, 'shipped'),
    (3007, 27, 'cancelled'),
    (3008, 28, 'returned'),
    (3009, 29, 'cancelled'),
    (3010, 30, 'shipped');
INSERT INTO order_items VALUES
    (3001, 120, 1, 19.00),
    (3001, 121, 1, 6.50),
    (3002, 120, 1, 19.00),
    (3002, 122, 1, 75.00),
    (3003, 121, 2, 6.50),
    (3003, 123, 1, 12.00),
    (3004, 124, 1, 30.00),
    (3005, 122, 1, 75.00),
    (3005, 123, 1, 12.00),
    (3006, 122, 1, 75.00),
    (3006, 123, 1, 12.00),
    (3007, 122, 1, 75.00),
    (3007, 123, 1, 12.00),
    (3008, 122, 1, 75.00),
    (3008, 124, 1, 30.00),
    (3009, 120, 1, 19.00),
    (3009, 124, 1, 30.00),
    (3010, 121, 1, 6.50),
    (3010, 124, 1, 30.00);
