-- name: Tie for first place
-- checks: Two products tie for the top revenue; the product with the next-highest revenue is still in the top two levels.
INSERT INTO products VALUES
    (100, 'Enamel kettle',   'kitchen', 50.00),
    (101, 'Stoneware bowl',  'kitchen', 25.00),
    (102, 'Bread bin',       'kitchen', 40.00),
    (103, 'Salad servers',   'kitchen', 25.00);
INSERT INTO order_items VALUES
    (6001, 100, 2, 50.00),
    (6002, 101, 4, 25.00),
    (6003, 102, 2, 40.00),
    (6004, 103, 2, 25.00);
