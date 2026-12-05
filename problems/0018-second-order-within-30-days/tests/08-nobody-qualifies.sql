-- name: Nobody came back quickly
-- checks: An empty result when no customer has two counted orders within 30 days.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2025-05-01 10:00:00'),
    (1001, 2, 'delivered', '2025-05-02 11:00:00'),
    (1002, 2, 'delivered', '2025-06-16 12:00:00'),
    (1003, 3, 'delivered', '2025-05-05 13:00:00'),
    (1004, 3, 'cancelled', '2025-05-08 14:00:00'),
    (1005, 4, 'cancelled', '2025-05-09 15:00:00');
