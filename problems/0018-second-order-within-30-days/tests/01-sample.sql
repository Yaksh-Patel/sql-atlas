-- name: Sample
-- checks: The example from the statement: quick and slow returners, a one-order customer, a cancelled first order, a returned order and a same-day second order.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2024-03-02 10:15:00'),
    (1001, 2, 'delivered', '2024-03-05 09:00:00'),
    (1002, 3, 'delivered', '2024-03-08 20:10:00'),
    (1003, 4, 'cancelled', '2024-03-10 11:00:00'),
    (1004, 1, 'delivered', '2024-03-20 18:40:00'),
    (1005, 5, 'delivered', '2024-03-15 23:30:00'),
    (1006, 4, 'delivered', '2024-04-02 08:00:00'),
    (1007, 2, 'shipped',   '2024-05-11 14:30:00'),
    (1008, 5, 'returned',  '2024-04-14 07:45:00'),
    (1009, 4, 'delivered', '2024-04-30 19:00:00'),
    (1010, 6, 'delivered', '2024-05-03 09:12:00'),
    (1011, 6, 'delivered', '2024-05-03 16:47:00'),
    (1012, 7, 'delivered', '2024-05-06 12:00:00'),
    (1013, 7, 'delivered', '2024-06-20 10:30:00'),
    (1014, 7, 'pending',   '2024-06-25 15:05:00');
