-- name: Ties broken by product ids
-- checks: Six pairs equal on orders_together and lift are ordered by product_a, then product_b, and the cut after five rows falls inside the tie.
INSERT INTO orders VALUES
    (6006, 51, 'delivered'),
    (6005, 52, 'delivered'),
    (6004, 53, 'delivered'),
    (6003, 54, 'delivered'),
    (6002, 55, 'delivered'),
    (6001, 56, 'delivered');
INSERT INTO order_items VALUES
    (6006, 155, 1, 13.00),
    (6006, 154, 1, 21.00),
    (6005, 150, 1, 17.00),
    (6005, 155, 1, 13.00),
    (6004, 154, 1, 21.00),
    (6004, 153, 1, 5.50),
    (6003, 153, 1, 5.50),
    (6003, 152, 1, 48.00),
    (6002, 152, 1, 48.00),
    (6002, 151, 1, 64.00),
    (6001, 151, 1, 64.00),
    (6001, 150, 1, 17.00);
