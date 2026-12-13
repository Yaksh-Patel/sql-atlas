-- name: Products with no category
-- checks: New products not yet filed under a category (blank category), viewed and bought in 2025, are left out entirely: no blank-category row.
INSERT INTO products VALUES
    (700, 'Sample candle, unnamed', NULL,      4.00),
    (701, 'Trial notebook',         NULL,      5.00),
    (710, 'Brass bookmark',         'stationery', 6.00),
    (711, 'Pencil case',            'stationery', 9.50),
    (720, 'Glass carafe',           'kitchen',   21.00);

INSERT INTO product_events VALUES
    (1, 700, 91,   'view',       '2025-09-09 09:00:00'),
    (2, 700, 91,   'purchase',   '2025-09-09 09:04:00'),
    (3, 701, 92,   'view',       '2025-09-10 10:00:00'),
    (4, 701, 92,   'purchase',   '2025-09-10 10:03:00'),
    (5, 710, 93,   'view',       '2025-01-20 14:00:00'),
    (6, 711, 94,   'view',       '2025-01-21 14:00:00'),
    (7, 711, 94,   'basket_add', '2025-01-21 14:01:00'),
    (8, 711, 94,   'purchase',   '2025-01-21 14:09:00'),
    (9, 720, NULL, 'view',       '2025-03-30 20:00:00'),
    (10, 720, 95,  'view',       '2025-03-31 20:00:00'),
    (11, 720, 95,  'purchase',   '2025-03-31 20:06:00');
