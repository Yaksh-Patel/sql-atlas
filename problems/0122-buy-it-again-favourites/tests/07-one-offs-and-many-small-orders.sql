-- name: Big one-off purchases and small regular ones
-- checks: A costly product bought once stays out of the line and the total; a cheap product in many orders sits below a dearer one in two; a customer with many orders but no repeat buy has no row; the names are not in alphabetical order.
INSERT INTO products VALUES
    (100, 'Oak tray'),
    (101, 'Beeswax candle'),
    (102, 'Linen napkin'),
    (106, 'Wool throw'),
    (107, 'Gift tag'),
    (110, 'Arc floor lamp');

INSERT INTO orders VALUES
    (1001, 4, 'delivered', '2025-01-07 09:30:00'),
    (1002, 4, 'delivered', '2025-02-07 09:30:00'),
    (1003, 4, 'delivered', '2025-03-07 09:30:00'),
    (1004, 4, 'delivered', '2025-04-07 09:30:00'),
    (1005, 4, 'delivered', '2025-05-07 09:30:00'),
    (1006, 4, 'delivered', '2025-06-07 09:30:00'),
    (1010, 7, 'delivered', '2025-02-01 10:00:00'),
    (1011, 7, 'delivered', '2025-03-01 10:00:00'),
    (1012, 7, 'delivered', '2025-04-01 10:00:00');

INSERT INTO order_items VALUES
    (1001, 107, 2, 0.60),
    (1001, 110, 1, 120.00),
    (1002, 107, 2, 0.60),
    (1002, 106, 1, 36.00),
    (1003, 107, 2, 0.60),
    (1003, 106, 1, 36.00),
    (1003, 101, 1, 12.50),
    (1004, 107, 2, 0.60),
    (1005, 107, 2, 0.60),
    (1005, 101, 1, 12.50),
    (1006, 107, 2, 0.60),
    (1010, 100, 1, 45.00),
    (1011, 101, 1, 12.50),
    (1012, 102, 1, 5.50);
