-- name: Single-product orders
-- checks: Delivered orders with only one product form no pair but still count in the total and in that product's order count, so they change the lift.
INSERT INTO orders VALUES
    (4001, 31, 'delivered'),
    (4002, 32, 'delivered'),
    (4003, 33, 'delivered'),
    (4004, 34, 'delivered'),
    (4005, 35, 'delivered'),
    (4006, 36, 'delivered'),
    (4007, 37, 'delivered'),
    (4008, 38, 'delivered'),
    (4009, 39, 'delivered'),
    (4010, 40, 'delivered'),
    (4011, 41, 'delivered');
INSERT INTO order_items VALUES
    (4001, 130, 1, 24.00),
    (4001, 131, 1, 11.00),
    (4002, 130, 1, 24.00),
    (4002, 131, 2, 11.00),
    (4003, 130, 1, 24.00),
    (4003, 132, 1, 58.00),
    (4004, 131, 1, 11.00),
    (4004, 132, 1, 58.00),
    (4005, 130, 3, 24.00),
    (4006, 130, 1, 24.00),
    (4007, 131, 1, 11.00),
    (4008, 133, 1, 7.25),
    (4009, 133, 2, 7.25),
    (4010, 132, 1, 58.00),
    (4011, 134, 1, 120.00);
