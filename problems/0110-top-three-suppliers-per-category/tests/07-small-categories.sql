-- name: Small categories
-- checks: Garden has one supplier with 2024 sales and stationery two, so they return one and two rows. Supplier 74's only 2024 order was cancelled and supplier 75 sold only in 2023: neither gets a row, not even with 0. Lighting sold nothing that counts in 2024 (a pending order and a 2025 order), so it has no rows.
INSERT INTO products VALUES
    (700, 'Hanging bird feeder', 'garden',     71, 22.00),
    (701, 'Notecard set',        'stationery', 72,  9.00),
    (702, 'Weekly planner',      'stationery', 73, 14.00),
    (703, 'Marbled notebook',    'stationery', 74, 11.00),
    (704, 'Brass paper clips',   'stationery', 75,  3.50),
    (705, 'Ceramic table lamp',  'lighting',   76, 58.00);

INSERT INTO orders VALUES
    (7001, 81, 'delivered', '2024-03-04 08:20:00'),
    (7002, 82, 'shipped',   '2024-05-09 12:45:00'),
    (7003, 83, 'delivered', '2024-11-15 17:05:00'),
    (7004, 84, 'cancelled', '2024-06-01 10:10:00'),
    (7005, 85, 'delivered', '2023-08-08 14:30:00'),
    (7006, 86, 'pending',   '2024-12-30 19:55:00'),
    (7007, 87, 'delivered', '2025-02-02 09:40:00');

INSERT INTO order_items VALUES
    (7001, 700,  3, 22.00),
    (7002, 701,  4,  9.00),
    (7003, 701,  2,  9.00),
    (7003, 702,  3, 14.00),
    (7004, 703, 10, 11.00),
    (7005, 704, 40,  3.50),
    (7006, 705,  2, 58.00),
    (7007, 705,  1, 58.00);
