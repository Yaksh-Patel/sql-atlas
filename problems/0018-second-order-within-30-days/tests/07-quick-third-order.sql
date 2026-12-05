-- name: A quick third order
-- checks: Only the gap between the first and second orders counts; a quick third order doesn't, and each customer appears once.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2025-04-01 09:00:00'),
    (1001, 1, 'delivered', '2025-06-15 10:00:00'),
    (1002, 1, 'delivered', '2025-06-20 11:00:00'),
    (1003, 2, 'delivered', '2025-04-03 12:00:00'),
    (1004, 2, 'delivered', '2025-04-10 13:00:00'),
    (1005, 2, 'returned',  '2025-04-12 14:00:00'),
    (1006, 3, 'delivered', '2025-04-08 15:00:00');
