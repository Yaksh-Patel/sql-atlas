-- name: At the moment of a change
-- checks: Orders placed exactly when a price changes (including a product's very first price) and one second before: the moment of a change takes the new price, never both. One order is placed on the morning of a 14:00 change and still takes the old price.
INSERT INTO price_history VALUES
    (140, 22.00, '2025-01-01 00:00:00', '2025-06-10 14:00:00'),
    (140, 24.00, '2025-06-10 14:00:00', NULL),
    (141,  8.40, '2025-02-01 00:00:00', '2025-07-01 00:00:00'),
    (141,  7.90, '2025-07-01 00:00:00', '2025-07-20 18:45:00'),
    (141,  8.90, '2025-07-20 18:45:00', NULL);
INSERT INTO orders VALUES
    (2001, 31, '2025-06-10 14:00:00'),
    (2002, 32, '2025-06-10 13:59:59'),
    (2003, 33, '2025-06-10 09:00:00'),
    (2004, 34, '2025-07-01 00:00:00'),
    (2005, 35, '2025-06-30 23:59:59'),
    (2006, 31, '2025-07-20 18:45:00'),
    (2007, 36, '2025-07-20 18:44:00'),
    (2008, 37, '2025-01-01 00:00:00');
INSERT INTO order_items VALUES
    (2001, 140, 1),
    (2002, 140, 1),
    (2003, 140, 2),
    (2004, 141, 3),
    (2005, 141, 3),
    (2006, 141, 1), (2006, 140, 1),
    (2007, 141, 2),
    (2008, 140, 1);
