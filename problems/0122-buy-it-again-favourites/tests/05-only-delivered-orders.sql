-- name: Orders that were not delivered
-- checks: Second orders that are pending, shipped, cancelled or returned make no repeat buy, and add no spend to one that already is.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle'),
    (102, 'Linen napkin'),
    (103, 'Stoneware mug'),
    (104, 'Dot-grid notebook'),
    (105, 'Brass hook');

INSERT INTO orders VALUES
    (1001, 1, 'delivered', '2025-01-04 09:00:00'),
    (1002, 1, 'pending', '2025-01-06 09:00:00'),
    (1003, 1, 'shipped', '2025-01-08 09:00:00'),
    (1004, 1, 'cancelled', '2025-01-10 09:00:00'),
    (1005, 1, 'returned', '2025-01-12 09:00:00'),
    (1006, 2, 'delivered', '2025-02-01 09:00:00'),
    (1007, 2, 'returned', '2025-02-03 09:00:00'),
    (1008, 2, 'delivered', '2025-02-05 09:00:00'),
    (1009, 2, 'cancelled', '2025-02-06 09:00:00'),
    (1010, 3, 'shipped', '2025-02-07 09:00:00'),
    (1011, 3, 'shipped', '2025-02-08 09:00:00');

INSERT INTO order_items VALUES
    (1001, 100, 1, 45.00),
    (1001, 101, 1, 12.50),
    (1001, 102, 1, 5.50),
    (1001, 103, 1, 14.00),
    (1002, 100, 1, 45.00),
    (1003, 101, 1, 12.50),
    (1004, 102, 1, 5.50),
    (1005, 103, 1, 14.00),
    (1006, 104, 1, 9.00),
    (1007, 104, 4, 9.00),
    (1008, 104, 1, 9.00),
    (1009, 104, 7, 9.00),
    (1010, 105, 1, 10.00),
    (1011, 105, 1, 10.00);
