-- name: Two orders in one day, and a price change
-- checks: Two orders on the same day, two at the very same moment, and a product whose price changed between orders are all repeat buys.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (103, 'Stoneware mug'),
    (105, 'Brass hook'),
    (106, 'Wool throw');

INSERT INTO orders VALUES
    (1001, 1, 'delivered', '2025-03-10 08:00:00'),
    (1002, 1, 'delivered', '2025-03-10 21:15:00'),
    (1003, 2, 'delivered', '2025-03-11 12:00:00'),
    (1004, 2, 'delivered', '2025-03-11 12:00:00'),
    (1005, 3, 'delivered', '2024-11-02 10:00:00'),
    (1006, 3, 'delivered', '2025-04-02 10:00:00');

INSERT INTO order_items VALUES
    (1001, 103, 1, 14.00),
    (1002, 103, 1, 14.00),
    (1003, 105, 1, 10.00),
    (1004, 105, 3, 10.00),
    (1005, 100, 1, 45.00),
    (1005, 106, 1, 36.00),
    (1006, 100, 1, 49.50),
    (1006, 106, 1, 32.00);
