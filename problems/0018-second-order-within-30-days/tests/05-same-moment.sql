-- name: Two orders at the same moment
-- checks: Two orders with the same ordered_at are the first and second orders, 0 days apart; the next distinct time is not the second order.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2024-09-14 13:05:22'),
    (1001, 1, 'delivered', '2024-09-14 13:05:22'),
    (1002, 2, 'delivered', '2024-09-20 10:00:00'),
    (1003, 2, 'shipped',   '2024-09-20 10:00:00'),
    (1004, 2, 'delivered', '2024-11-30 17:45:00'),
    (1005, 3, 'delivered', '2024-09-02 08:00:00'),
    (1006, 3, 'delivered', '2024-09-25 08:00:00');
