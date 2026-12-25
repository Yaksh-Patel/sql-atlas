-- name: Bought twice in one order
-- checks: A product split over two lines of one order, or bought two at a time, is still in one order; split lines in a real repeat buy all add to its spend.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle'),
    (103, 'Stoneware mug'),
    (104, 'Dot-grid notebook'),
    (105, 'Brass hook');

INSERT INTO orders VALUES
    (1001, 1, 'delivered', '2025-01-05 10:00:00'),
    (1002, 1, 'delivered', '2025-02-05 10:00:00'),
    (1003, 2, 'delivered', '2025-02-07 10:00:00'),
    (1004, 2, 'delivered', '2025-02-09 10:00:00'),
    (1005, 4, 'delivered', '2025-03-01 10:00:00'),
    (1006, 4, 'delivered', '2025-03-02 10:00:00');

INSERT INTO order_items VALUES
    (1001, 100, 1, 45.00),
    (1001, 100, 1, 45.00),
    (1001, 101, 1, 12.50),
    (1002, 101, 2, 12.50),
    (1002, 101, 1, 12.50),
    (1003, 103, 6, 14.00),
    (1004, 104, 1, 9.00),
    (1004, 104, 1, 9.00),
    (1005, 105, 2, 10.00),
    (1006, 105, 1, 10.00);
