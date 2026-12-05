-- name: Five months in one year
-- checks: The year-to-date total grows month by month; it is not the whole year's total on every row.
INSERT INTO orders VALUES
    (1009, 'delivered', 120.00, '2024-05-28 18:00:00'),
    (1001, 'delivered',  80.00, '2024-01-09 11:30:00'),
    (1006, 'delivered',  45.50, '2024-04-02 07:15:00'),
    (1000, 'delivered',  60.00, '2024-01-04 09:00:00'),
    (1003, 'delivered', 210.00, '2024-02-21 13:45:00'),
    (1002, 'delivered',  35.25, '2024-02-03 16:20:00'),
    (1004, 'shipped',    99.00, '2024-03-30 10:00:00'),
    (1005, 'delivered', 150.00, '2024-03-12 12:00:00'),
    (1007, 'delivered',  19.99, '2024-04-19 20:40:00'),
    (1008, 'delivered', 300.00, '2024-05-05 08:05:00');
