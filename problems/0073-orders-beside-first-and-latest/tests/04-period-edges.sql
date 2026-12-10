-- name: The edges of the half-year
-- checks: Orders at 2025-01-01 00:00:00 and 2025-06-30 23:59:59 are in the period; the customer's first delivered order at 2024-12-31 23:59:59 and latest at 2025-07-01 00:00:00 are not rows of their own, but still give the first and latest amounts.
INSERT INTO orders VALUES
    (1301, 31, 'delivered', 20.00, '2024-12-31 23:59:59'),
    (1302, 31, 'delivered', 35.00, '2025-01-01 00:00:00'),
    (1303, 32, 'delivered', 61.50, '2025-01-01 00:00:00'),
    (1304, 32, 'delivered', 27.30, '2025-03-17 10:30:00'),
    (1305, 31, 'delivered', 41.00, '2025-06-30 23:59:59'),
    (1306, 31, 'delivered', 90.00, '2025-07-01 00:00:00'),
    (1307, 32, 'delivered', 73.10, '2025-06-30 00:00:00'),
    (1308, 33, 'delivered', 15.00, '2024-06-30 12:00:00'),
    (1309, 33, 'delivered', 99.00, '2025-07-01 09:00:00');
