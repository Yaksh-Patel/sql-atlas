-- name: One delivery per customer
-- checks: Each customer has a single delivered order, so it is their first and latest, and change_from_first is 0; another customer's orders never stand in for it.
INSERT INTO orders VALUES
    (1401, 41, 'delivered',  88.00, '2025-01-21 10:10:00'),
    (1402, 42, 'cancelled',  14.50, '2025-02-02 16:00:00'),
    (1403, 42, 'delivered',  23.75, '2025-02-09 13:25:00'),
    (1404, 43, 'delivered', 152.40, '2025-03-30 08:40:00'),
    (1405, 41, 'pending',    46.00, '2025-04-15 21:05:00'),
    (1406, 44, 'delivered',   9.99, '2025-05-27 17:30:00'),
    (1407, 43, 'returned',   67.00, '2025-06-12 11:50:00');
