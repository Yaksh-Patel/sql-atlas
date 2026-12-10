-- name: Off sale for a while
-- checks: A product off sale from December to March comes back at a new price that is still current: orders from before the gap keep the old price and are not also priced at the new one.
INSERT INTO price_history VALUES
    (170,  5.60, '2024-02-01 00:00:00', '2024-12-01 00:00:00'),
    (170,  6.20, '2025-03-01 00:00:00', NULL),
    (171, 27.50, '2024-01-01 00:00:00', '2025-01-15 00:00:00'),
    (171, 29.00, '2025-01-15 00:00:00', NULL);
INSERT INTO orders VALUES
    (6001, 71, '2024-06-05 13:20:00'),
    (6002, 72, '2024-11-30 23:59:00'),
    (6003, 73, '2025-03-01 00:00:00'),
    (6004, 71, '2025-01-20 10:10:00'),
    (6005, 74, '2025-04-09 18:00:00');
INSERT INTO order_items VALUES
    (6001, 170, 5), (6001, 171, 1),
    (6002, 170, 2),
    (6003, 170, 3), (6003, 171, 1),
    (6004, 171, 2),
    (6005, 170, 1);
