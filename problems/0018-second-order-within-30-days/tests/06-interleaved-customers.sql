-- name: Customers ordering in between each other
-- checks: The first order must be the same customer's, not whichever order anyone placed just before.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2025-01-05 10:00:00'),
    (1001, 2, 'delivered', '2025-01-10 11:00:00'),
    (1002, 2, 'delivered', '2025-02-01 12:00:00'),
    (1003, 3, 'delivered', '2025-02-15 09:00:00'),
    (1004, 3, 'delivered', '2025-02-28 15:00:00'),
    (1005, 4, 'delivered', '2025-03-01 08:00:00'),
    (1006, 4, 'delivered', '2025-03-03 18:00:00'),
    (1007, 1, 'delivered', '2025-03-20 14:00:00');
