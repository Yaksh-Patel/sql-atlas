-- name: Sample
-- checks: The example from the statement: five months across New Year, a month with only a cancelled and a pending order, and orders in other statuses that don't count.
INSERT INTO orders VALUES
    (1000, 'delivered',  42.50, '2024-11-03 10:15:00'),
    (1001, 'delivered', 118.00, '2024-11-19 16:40:00'),
    (1002, 'cancelled',  65.00, '2024-11-25 09:05:00'),
    (1003, 'delivered', 230.25, '2024-12-02 12:00:00'),
    (1004, 'delivered',  15.75, '2024-12-14 08:30:00'),
    (1005, 'returned',   88.00, '2024-12-20 19:45:00'),
    (1006, 'delivered', 310.00, '2024-12-31 23:50:00'),
    (1007, 'delivered',  64.90, '2025-01-01 00:10:00'),
    (1008, 'shipped',    49.00, '2025-01-18 14:20:00'),
    (1009, 'delivered',  27.30, '2025-01-27 11:00:00'),
    (1010, 'cancelled', 140.00, '2025-02-11 13:30:00'),
    (1011, 'pending',    22.00, '2025-02-26 17:05:00'),
    (1012, 'delivered',  95.60, '2025-03-04 09:40:00'),
    (1013, 'delivered', 410.00, '2025-03-22 15:55:00'),
    (1014, 'pending',    33.00, '2025-03-30 21:10:00');
