-- name: Quiet months in the middle
-- checks: Months with no delivered orders still appear with revenue 0, and the change is always against the month just before.
INSERT INTO orders VALUES
    (1000, 'delivered', 140.00, '2025-04-07 10:20:00'),
    (1001, 'delivered',  60.00, '2025-04-22 15:00:00'),
    (1002, 'cancelled', 300.00, '2025-06-14 11:11:00'),
    (1003, 'delivered',  85.50, '2025-07-03 09:30:00'),
    (1004, 'delivered', 112.00, '2025-08-19 19:05:00'),
    (1005, 'delivered',  40.00, '2025-08-30 08:45:00');
