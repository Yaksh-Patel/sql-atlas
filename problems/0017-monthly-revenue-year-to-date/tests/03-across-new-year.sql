-- name: Across New Year
-- checks: The year-to-date total starts again in January, and January's change is measured against December.
INSERT INTO orders VALUES
    (1000, 'delivered', 250.00, '2023-10-06 10:00:00'),
    (1001, 'delivered', 175.40, '2023-11-11 14:30:00'),
    (1002, 'delivered', 420.00, '2023-12-01 09:15:00'),
    (1003, 'delivered', 380.00, '2023-12-31 23:59:59'),
    (1004, 'delivered', 130.00, '2024-01-01 00:00:00'),
    (1005, 'delivered',  95.00, '2024-01-20 17:45:00'),
    (1006, 'delivered', 160.80, '2024-02-14 12:10:00'),
    (1007, 'delivered', 210.00, '2024-03-08 08:50:00');
