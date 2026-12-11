-- name: Lines with the same total
-- checks: Two lines of one order can come to the same amount (1 x 12.00 and 2 x 6.00, or two products at the same price): each line is added, so the order total counts both.
INSERT INTO price_history VALUES
    (180, 12.00, '2025-01-01 00:00:00', '2025-06-01 00:00:00'),
    (180, 15.00, '2025-06-01 00:00:00', NULL),
    (181,  6.00, '2025-01-01 00:00:00', NULL),
    (182, 12.00, '2025-02-01 00:00:00', NULL);
INSERT INTO orders VALUES
    (7001, 81, '2025-03-10 10:00:00'),
    (7002, 82, '2025-03-11 15:30:00'),
    (7003, 83, '2025-07-02 09:45:00'),
    (7004, 81, '2025-07-03 18:20:00');
INSERT INTO order_items VALUES
    (7001, 180, 1), (7001, 182, 1),
    (7002, 180, 1), (7002, 181, 2), (7002, 182, 3),
    (7003, 180, 2), (7003, 181, 5),
    (7004, 181, 1);
