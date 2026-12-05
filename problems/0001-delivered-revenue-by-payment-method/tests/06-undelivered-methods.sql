-- name: Methods used only on undelivered orders
-- checks: A payment method that appears only on pending, shipped, returned or cancelled orders must not appear at all.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card',          150.00, '2024-09-10 09:00:00'),
    (1001, 2, 'delivered', 'card',           49.90, '2024-09-10 10:00:00'),
    (1002, 3, 'returned',  'gift_card',      20.00, '2024-09-11 11:00:00'),
    (1003, 4, 'shipped',   'gift_card',      35.00, '2024-09-12 12:00:00'),
    (1004, 5, 'pending',   'bank_transfer', 410.00, '2024-09-13 13:00:00'),
    (1005, 6, 'cancelled', 'bank_transfer',  75.00, '2024-09-14 14:00:00');
