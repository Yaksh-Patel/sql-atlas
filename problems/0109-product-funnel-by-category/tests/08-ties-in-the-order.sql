-- name: Ties in the order
-- checks: Kitchen (1 of 2) and garden (2 of 4) tie at 50.0, and lighting and stationery are both blank: each pair is ordered by category; the rows go in reversed.
INSERT INTO products VALUES
    (800, 'Stationery box',     'stationery', 16.00),
    (801, 'Postcard set',       'stationery',  8.00),
    (810, 'Table lamp, linen',  'lighting',   58.00),
    (820, 'Throw pillow',       'textiles',   21.00),
    (821, 'Bath mat',           'textiles',   19.00),
    (822, 'Hand towel',         'textiles',    9.00),
    (830, 'Salad servers',      'kitchen',    15.00),
    (831, 'Egg cups (4)',       'kitchen',    12.00),
    (840, 'Hanging basket',     'garden',     23.00),
    (841, 'Hose reel',          'garden',     45.00),
    (842, 'Cloche',             'garden',     18.00),
    (843, 'Potting tray',       'garden',     16.00);

INSERT INTO product_events VALUES
    (501, 843, 101, 'view',     '2025-05-01 10:00:00'),
    (502, 842, 102, 'view',     '2025-05-02 10:00:00'),
    (503, 842, 102, 'purchase', '2025-05-02 10:05:00'),
    (504, 841, 103, 'view',     '2025-05-03 10:00:00'),
    (505, 840, 104, 'view',     '2025-05-04 10:00:00'),
    (506, 840, 104, 'purchase', '2025-05-04 10:05:00'),
    (507, 831, 105, 'view',     '2025-06-01 10:00:00'),
    (508, 830, 106, 'view',     '2025-06-02 10:00:00'),
    (509, 830, 106, 'purchase', '2025-06-02 10:06:00'),
    (510, 822, 107, 'view',     '2025-07-01 11:00:00'),
    (511, 821, 108, 'view',     '2025-07-02 11:00:00'),
    (512, 820, 109, 'view',     '2025-07-03 11:00:00'),
    (513, 820, 109, 'purchase', '2025-07-03 11:30:00'),
    (514, 810, 110, 'wishlist_add', '2025-08-01 12:00:00'),
    (515, 801, 111, 'view',     '2024-08-01 12:00:00');
