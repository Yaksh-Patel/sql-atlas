-- name: Other statuses before and after
-- checks: Orders in other statuses before the first or after the last delivered order don't extend the report.
INSERT INTO orders VALUES
    (1000, 'cancelled', 220.00, '2024-08-12 10:00:00'),
    (1001, 'delivered',  90.00, '2024-09-03 11:00:00'),
    (1002, 'returned',   45.00, '2024-09-17 13:00:00'),
    (1003, 'delivered', 140.00, '2024-10-09 15:30:00'),
    (1004, 'delivered',  65.75, '2024-11-25 16:45:00'),
    (1005, 'shipped',    80.00, '2024-12-02 09:20:00'),
    (1006, 'pending',    25.00, '2025-01-06 18:00:00');
