-- name: Many orders per product
-- checks: A product's revenue adds up every order line it appears in, at the price paid on each line.
INSERT INTO products VALUES
    (130, 'Leather journal', 'stationery', 32.00),
    (131, 'Brass bookmark',  'stationery', 12.00),
    (132, 'Ink refills',     'stationery',  6.00),
    (133, 'Letter set',      'stationery', 24.00);
INSERT INTO order_items VALUES
    (4001, 130, 1, 32.00),
    (4002, 130, 1, 32.00),
    (4003, 130, 2, 28.80),
    (4004, 131, 3, 12.00),
    (4005, 131, 2, 12.00),
    (4006, 131, 1, 10.00),
    (4001, 132, 10, 6.00),
    (4007, 132, 5,  6.00),
    (4008, 133, 3, 24.00),
    (4002, 133, 1, 21.60);
