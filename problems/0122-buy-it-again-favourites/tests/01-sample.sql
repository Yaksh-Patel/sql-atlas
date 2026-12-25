-- name: Sample
-- checks: The example data: customer 3 has five repeat buys, customer 8 two, customer 5 one, and customer 11 bought two mugs in one order and never came back for them; an order with a product on two lines, and a cancelled order.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle'),
    (102, 'Linen napkin'),
    (103, 'Stoneware mug'),
    (104, 'Dot-grid notebook'),
    (105, 'Brass hook'),
    (106, 'Wool throw'),
    (107, 'Gift tag'),
    (110, 'Arc floor lamp');

INSERT INTO orders VALUES
    (1001, 3, 'delivered', '2025-01-14 09:20:00'),
    (1002, 8, 'delivered', '2025-01-20 18:05:00'),
    (1003, 3, 'delivered', '2025-02-02 11:45:00'),
    (1004, 11, 'delivered', '2025-02-11 15:30:00'),
    (1005, 3, 'delivered', '2025-03-08 08:10:00'),
    (1006, 5, 'delivered', '2025-03-15 20:40:00'),
    (1007, 8, 'delivered', '2025-04-01 07:55:00'),
    (1008, 5, 'delivered', '2025-04-19 13:00:00'),
    (1009, 11, 'cancelled', '2025-05-06 10:25:00');

INSERT INTO order_items VALUES
    (1001, 100, 1, 45.00),
    (1001, 106, 1, 36.00),
    (1001, 107, 5, 0.60),
    (1002, 101, 2, 12.50),
    (1002, 104, 1, 9.00),
    (1003, 100, 1, 45.00),
    (1003, 105, 2, 10.00),
    (1003, 102, 2, 5.50),
    (1004, 103, 2, 14.00),
    (1004, 110, 1, 120.00),
    (1005, 106, 1, 36.00),
    (1005, 105, 2, 10.00),
    (1005, 102, 2, 5.50),
    (1005, 107, 5, 0.60),
    (1006, 104, 1, 9.00),
    (1006, 104, 2, 9.00),
    (1006, 103, 1, 14.00),
    (1007, 101, 1, 12.50),
    (1007, 104, 3, 9.00),
    (1008, 103, 3, 14.00),
    (1009, 103, 1, 14.00);
