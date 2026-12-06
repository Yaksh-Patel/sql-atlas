-- name: No pairs among delivered orders
-- checks: Every delivered order holds a single product (one split over two lines); the only multi-product orders were cancelled or are still pending, so the result is empty.
INSERT INTO orders VALUES
    (8001, 71, 'delivered'),
    (8002, 72, 'delivered'),
    (8003, 73, 'cancelled'),
    (8004, 74, 'pending');
INSERT INTO order_items VALUES
    (8001, 170, 1, 44.00),
    (8001, 170, 1, 40.00),
    (8002, 171, 2, 18.50),
    (8003, 170, 1, 44.00),
    (8003, 171, 1, 18.50),
    (8004, 171, 1, 18.50),
    (8004, 172, 1, 6.00);
