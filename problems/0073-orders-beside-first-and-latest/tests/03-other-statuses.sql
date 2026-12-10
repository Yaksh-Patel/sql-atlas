-- name: Orders that weren't delivered
-- checks: Cancelled, returned, shipped and pending orders before a customer's first delivery and after their latest one are ignored, and a customer whose only orders in the period were cancelled or returned gets no rows.
INSERT INTO orders VALUES
    (1201, 21, 'cancelled', 100.00, '2024-10-02 12:10:00'),
    (1202, 22, 'delivered',  58.00, '2024-11-18 09:30:00'),
    (1203, 21, 'returned',   70.00, '2024-12-09 16:45:00'),
    (1204, 21, 'delivered',  45.00, '2025-02-14 11:00:00'),
    (1205, 22, 'cancelled',  36.25, '2025-02-20 18:15:00'),
    (1206, 23, 'returned',  130.00, '2025-03-03 10:05:00'),
    (1207, 21, 'shipped',    12.00, '2025-03-07 13:40:00'),
    (1208, 23, 'delivered',  84.60, '2025-03-26 15:50:00'),
    (1209, 21, 'delivered',  65.00, '2025-04-19 20:25:00'),
    (1210, 22, 'returned',   41.90, '2025-05-08 08:20:00'),
    (1211, 23, 'delivered',  19.95, '2025-06-04 12:35:00'),
    (1212, 23, 'cancelled', 245.00, '2025-08-12 17:00:00'),
    (1213, 21, 'pending',    30.00, '2025-11-28 09:10:00'),
    (1214, 21, 'cancelled', 500.00, '2025-12-02 22:40:00');
