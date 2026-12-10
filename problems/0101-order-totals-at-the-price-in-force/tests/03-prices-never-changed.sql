-- name: Prices that never changed
-- checks: Every product has a single price that is still current (valid_to NULL), so every line is at that price and every order has a total.
INSERT INTO price_history VALUES
    (102, 14.50, '2024-02-01 00:00:00', NULL),
    (118, 39.00, '2024-07-15 12:00:00', NULL),
    (125,  3.95, '2023-11-01 00:00:00', NULL);
INSERT INTO orders VALUES
    (3001, 41, '2025-01-09 10:00:00'),
    (3002, 42, '2025-03-22 17:35:00'),
    (3003, 43, '2025-08-30 08:05:00'),
    (3004, 41, '2025-11-11 21:50:00');
INSERT INTO order_items VALUES
    (3001, 102, 2), (3001, 125, 6),
    (3002, 118, 1),
    (3003, 102, 1), (3003, 118, 1), (3003, 125, 1),
    (3004, 125, 10);
