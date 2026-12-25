-- name: Equal spend
-- checks: Products level on spend for first place and across third and fourth place, and all five of one customer level: the lower product_id goes first and only three are named.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle'),
    (102, 'Linen napkin'),
    (103, 'Stoneware mug'),
    (104, 'Dot-grid notebook'),
    (105, 'Brass hook'),
    (106, 'Wool throw'),
    (107, 'Gift tag'),
    (108, 'Seed packet'),
    (109, 'Copper whisk'),
    (110, 'Arc floor lamp'),
    (111, 'Jute twine');

INSERT INTO orders VALUES
    (1001, 6, 'delivered', '2025-01-03 09:00:00'),
    (1002, 6, 'delivered', '2025-01-21 17:30:00'),
    (1003, 7, 'delivered', '2025-02-03 09:00:00'),
    (1004, 7, 'delivered', '2025-02-21 17:30:00'),
    (1005, 9, 'delivered', '2025-03-03 09:00:00'),
    (1006, 9, 'delivered', '2025-03-21 17:30:00');

INSERT INTO order_items VALUES
    (1001, 109, 2, 10.00),
    (1001, 101, 1, 20.00),
    (1001, 104, 1, 30.00),
    (1002, 109, 2, 10.00),
    (1002, 101, 1, 20.00),
    (1002, 104, 1, 30.00),
    (1003, 110, 1, 120.00),
    (1003, 106, 1, 36.00),
    (1003, 108, 4, 2.50),
    (1003, 103, 1, 10.00),
    (1003, 102, 2, 5.00),
    (1004, 110, 1, 120.00),
    (1004, 106, 1, 36.00),
    (1004, 108, 4, 2.50),
    (1004, 103, 1, 10.00),
    (1004, 102, 2, 5.00),
    (1005, 111, 2, 3.00),
    (1005, 107, 10, 0.60),
    (1005, 105, 1, 6.00),
    (1005, 102, 1, 6.00),
    (1005, 100, 1, 6.00),
    (1006, 111, 2, 3.00),
    (1006, 107, 10, 0.60),
    (1006, 105, 1, 6.00),
    (1006, 102, 1, 6.00),
    (1006, 100, 1, 6.00);
