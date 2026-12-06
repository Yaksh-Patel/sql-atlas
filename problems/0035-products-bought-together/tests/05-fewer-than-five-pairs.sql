-- name: Fewer than five pairs
-- checks: When only two different pairs exist, both are returned, each once, and no product is paired with itself.
INSERT INTO orders VALUES
    (5001, 42, 'delivered'),
    (5002, 43, 'delivered'),
    (5003, 44, 'delivered'),
    (5004, 45, 'delivered');
INSERT INTO order_items VALUES
    (5001, 140, 1, 15.00),
    (5001, 141, 1, 26.00),
    (5002, 140, 2, 15.00),
    (5002, 141, 1, 26.00),
    (5003, 141, 1, 26.00),
    (5003, 142, 1, 9.00),
    (5004, 142, 4, 9.00);
