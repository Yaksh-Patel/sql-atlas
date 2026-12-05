-- name: Sample
-- checks: The example from the statement.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', 'card',          120.00, '2024-03-01 09:15:00'),
    (1001, 2, 'delivered', 'paypal',         45.50, '2024-03-01 11:02:00'),
    (1002, 3, 'cancelled', 'card',          300.00, '2024-03-02 08:40:00'),
    (1003, 9, 'delivered', 'card',           80.25, '2024-03-03 19:20:00'),
    (1004, 4, 'returned',  'gift_card',      60.00, '2024-03-04 13:00:00'),
    (1005, 5, 'delivered', NULL,             22.00, '2024-03-05 10:10:00'),
    (1006, 2, 'shipped',   'paypal',         99.99, '2024-03-06 16:45:00'),
    (1007, 6, 'delivered', 'gift_card',      35.00, '2024-03-07 12:30:00'),
    (1008, 3, 'pending',   NULL,             15.00, '2024-03-08 09:00:00'),
    (1009, 7, 'delivered', 'paypal',         64.50, '2024-03-08 17:25:00'),
    (1010, 4, 'delivered', 'card',          210.00, '2024-03-09 20:05:00'),
    (1011, 8, 'cancelled', 'bank_transfer', 450.00, '2024-03-10 07:55:00');
