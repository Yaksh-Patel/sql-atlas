-- name: Viewed, never bought
-- checks: Stationery and lighting products were viewed and basketed in 2025 but never bought (lighting only in 2024): their rate is 0.0, not blank, and they sort after the categories that sold.
INSERT INTO products VALUES
    (400, 'Letterpress cards (6)', 'stationery',  14.00),
    (401, 'Washi tape trio',       'stationery',   6.50),
    (402, 'Desk tidy',             'stationery',  18.00),
    (410, 'Wall sconce',           'lighting',    64.00),
    (411, 'Candle lantern',        'lighting',    24.00),
    (420, 'Herb planter',          'garden',      21.00),
    (421, 'Garden kneeler',        'garden',      15.00),
    (422, 'Bird feeder',           'garden',      17.50);

INSERT INTO product_events VALUES
    (70, 400, 51,   'view',       '2025-02-10 10:00:00'),
    (71, 400, 51,   'basket_add', '2025-02-10 10:02:00'),
    (72, 401, 52,   'view',       '2025-02-11 11:00:00'),
    (73, 402, NULL, 'view',       '2025-04-01 09:30:00'),
    (74, 402, 53,   'view',       '2025-04-02 09:30:00'),
    (75, 402, 53,   'basket_add', '2025-04-02 09:31:00'),
    (76, 410, 54,   'view',       '2025-05-05 20:00:00'),
    (77, 411, 55,   'view',       '2024-09-09 12:00:00'),
    (78, 411, 55,   'purchase',   '2024-09-09 12:10:00'),
    (79, 411, 56,   'view',       '2025-09-09 12:00:00'),
    (80, 420, 57,   'view',       '2025-06-01 08:00:00'),
    (81, 420, 57,   'purchase',   '2025-06-01 08:05:00'),
    (82, 421, 58,   'view',       '2025-06-02 08:00:00'),
    (83, 422, 58,   'view',       '2025-06-02 08:03:00');
