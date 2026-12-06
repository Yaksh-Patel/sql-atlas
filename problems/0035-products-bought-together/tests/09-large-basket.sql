-- name: A large basket
-- checks: One order with five products makes ten pairs at once; lifts that don't divide evenly are rounded to two places (1.33, 0.67).
INSERT INTO orders VALUES
    (9001, 81, 'delivered'),
    (9002, 82, 'delivered'),
    (9003, 83, 'delivered'),
    (9004, 84, 'delivered');
INSERT INTO order_items VALUES
    (9001, 180, 1, 12.00),
    (9001, 181, 2, 8.00),
    (9001, 182, 1, 65.00),
    (9001, 183, 1, 23.00),
    (9001, 184, 3, 4.00),
    (9002, 180, 1, 12.00),
    (9002, 181, 1, 8.00),
    (9002, 182, 1, 65.00),
    (9003, 180, 1, 12.00),
    (9003, 183, 1, 23.00),
    (9004, 181, 1, 8.00);
