-- name: Two orders on the same day
-- checks: Orders on the same day at different times go by the time, not by order_id: the morning order is the first even though its id is higher, and the evening order is the latest even though its id is lower.
INSERT INTO orders VALUES
    (1601, 61, 'delivered', 80.00, '2025-03-10 18:30:00'),
    (1602, 61, 'delivered', 35.00, '2025-03-10 08:15:00'),
    (1603, 61, 'delivered', 52.00, '2025-05-20 21:45:00'),
    (1604, 61, 'delivered', 99.00, '2025-05-20 07:00:00'),
    (1605, 62, 'delivered', 18.50, '2025-04-02 12:00:00');
