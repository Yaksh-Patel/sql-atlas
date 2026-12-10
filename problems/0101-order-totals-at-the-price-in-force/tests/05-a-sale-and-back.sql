-- name: A sale and back again
-- checks: Two products drop in price for a few days and go back to their old price, with the history rows stored out of order: orders before, during and after the sale each take their own period's price, not today's.
INSERT INTO price_history VALUES
    (160, 40.00, '2025-12-02 00:00:00', NULL),
    (161, 15.00, '2025-12-01 06:00:00', NULL),
    (160, 30.00, '2025-11-28 00:00:00', '2025-12-02 00:00:00'),
    (161, 12.00, '2025-11-28 06:00:00', '2025-12-01 06:00:00'),
    (160, 40.00, '2024-10-01 00:00:00', '2025-11-28 00:00:00'),
    (161, 15.00, '2025-01-10 00:00:00', '2025-11-28 06:00:00');
INSERT INTO orders VALUES
    (5001, 61, '2025-11-27 22:10:00'),
    (5002, 62, '2025-11-28 07:30:00'),
    (5003, 63, '2025-11-30 12:00:00'),
    (5004, 61, '2025-12-01 05:59:00'),
    (5005, 64, '2025-12-03 09:15:00'),
    (5006, 65, '2025-03-18 16:45:00');
INSERT INTO order_items VALUES
    (5001, 160, 1), (5001, 161, 2),
    (5002, 160, 2), (5002, 161, 1),
    (5003, 160, 1),
    (5004, 161, 4),
    (5005, 160, 1), (5005, 161, 1),
    (5006, 161, 3);
