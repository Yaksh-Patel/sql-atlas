-- name: Sample
-- checks: The example from the statement: a first delivered order from 2024, a latest one from after June, a cancelled order before a customer's first delivery, a returned and a pending order after a one-delivery customer's only delivery, and a customer whose only delivery in the period falls on 30 June.
INSERT INTO orders VALUES
    (1000, 4, 'delivered', 210.00, '2024-09-03 15:30:00'),
    (1001, 1, 'delivered',  52.40, '2024-11-14 09:20:00'),
    (1002, 2, 'cancelled',  95.00, '2024-12-20 22:15:00'),
    (1003, 1, 'delivered',  38.90, '2025-01-08 13:05:00'),
    (1004, 2, 'delivered',  29.99, '2025-01-19 10:40:00'),
    (1005, 6, 'delivered', 145.00, '2025-01-30 14:10:00'),
    (1006, 1, 'cancelled', 120.00, '2025-02-11 08:30:00'),
    (1007, 3, 'delivered',  18.75, '2025-02-27 12:00:00'),
    (1008, 5, 'returned',   44.00, '2025-03-01 17:50:00'),
    (1009, 1, 'delivered',  74.15, '2025-03-22 19:45:00'),
    (1010, 6, 'delivered',  33.60, '2025-03-30 09:55:00'),
    (1011, 2, 'delivered', 112.50, '2025-04-07 16:20:00'),
    (1012, 3, 'returned',   64.00, '2025-05-02 11:35:00'),
    (1013, 6, 'delivered',  58.80, '2025-05-14 17:25:00'),
    (1014, 4, 'delivered',  47.20, '2025-06-30 21:40:00'),
    (1015, 1, 'delivered',  66.00, '2025-08-30 11:10:00'),
    (1016, 5, 'delivered',  81.30, '2025-09-12 08:05:00'),
    (1017, 4, 'delivered',  89.90, '2025-10-04 13:15:00'),
    (1018, 3, 'pending',    27.50, '2025-11-21 20:00:00');
