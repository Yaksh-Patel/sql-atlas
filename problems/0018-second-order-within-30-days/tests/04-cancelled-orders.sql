-- name: Cancelled orders
-- checks: Cancelled orders are ignored entirely: they are never the first or the second order, and don't make a one-order customer qualify.
INSERT INTO orders VALUES
    (1000, 1, 'cancelled', '2024-08-01 10:00:00'),
    (1001, 1, 'delivered', '2024-08-20 11:00:00'),
    (1002, 1, 'delivered', '2024-10-01 12:00:00'),
    (1003, 2, 'delivered', '2024-08-05 09:30:00'),
    (1004, 2, 'cancelled', '2024-08-07 14:00:00'),
    (1005, 2, 'pending',   '2024-08-30 16:20:00'),
    (1006, 3, 'delivered', '2024-08-10 13:00:00'),
    (1007, 3, 'cancelled', '2024-08-12 13:05:00'),
    (1008, 4, 'cancelled', '2024-08-15 08:00:00'),
    (1009, 4, 'cancelled', '2024-08-16 08:00:00');
