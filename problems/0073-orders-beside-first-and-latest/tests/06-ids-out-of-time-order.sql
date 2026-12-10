-- name: Order ids out of time order
-- checks: Some orders were imported late, so a later order can have a lower order_id: first and latest follow ordered_at, and order_id only settles a tie. Two customers' orders interleave.
INSERT INTO orders VALUES
    (1501, 51, 'delivered',  64.20, '2025-06-02 15:45:00'),
    (1502, 51, 'delivered',  38.00, '2025-03-09 11:20:00'),
    (1503, 52, 'delivered', 120.00, '2025-05-01 09:00:00'),
    (1504, 52, 'delivered',  56.70, '2025-02-14 19:35:00'),
    (1510, 51, 'delivered',  12.40, '2025-01-05 08:15:00'),
    (1511, 52, 'delivered',  33.30, '2025-09-20 14:00:00'),
    (1512, 51, 'delivered',  47.85, '2025-04-11 12:30:00'),
    (1513, 52, 'delivered', 210.00, '2024-08-08 18:05:00');
