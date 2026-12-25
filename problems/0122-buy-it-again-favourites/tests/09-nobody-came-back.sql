-- name: Nobody came back
-- checks: No customer has the same product in two delivered orders, though two customers share one: no rows.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle');

INSERT INTO orders VALUES
    (1001, 1, 'delivered', '2025-01-02 09:00:00'),
    (1002, 2, 'delivered', '2025-01-03 09:00:00'),
    (1003, 1, 'delivered', '2025-01-04 09:00:00'),
    (1004, 2, 'pending', '2025-01-05 09:00:00');

INSERT INTO order_items VALUES
    (1001, 100, 1, 45.00),
    (1002, 100, 1, 45.00),
    (1003, 101, 2, 12.50),
    (1004, 100, 1, 45.00);
