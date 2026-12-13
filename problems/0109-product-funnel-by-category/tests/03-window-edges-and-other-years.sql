-- name: Window edges and other years
-- checks: Events at 23:59:59 on 31 December 2024 are out and at 00:00:00 on 1 January 2025 in; a view and purchase in the evening of 31 December 2025 count; textiles had events only in 2023 and 2024, so it shows 0 viewed and a blank rate.
INSERT INTO products VALUES
    (200, 'Cast iron skillet',   'kitchen',  42.00),
    (201, 'Bamboo steamer',      'kitchen',  19.00),
    (202, 'Pestle and mortar',   'kitchen',  26.00),
    (203, 'Oven glove',          'kitchen',   8.50),
    (210, 'Waffle bath towel',   'textiles', 22.00),
    (211, 'Chunky knit blanket', 'textiles', 95.00);

INSERT INTO product_events VALUES
    (300, 200, 41, 'view',       '2024-12-31 23:59:59'),
    (301, 200, 41, 'purchase',   '2024-12-31 23:59:59'),
    (302, 201, 42, 'view',       '2025-01-01 00:00:00'),
    (303, 201, 42, 'purchase',   '2025-01-01 00:00:00'),
    (304, 202, 43, 'view',       '2025-12-31 19:40:00'),
    (305, 202, 43, 'basket_add', '2025-12-31 19:41:00'),
    (306, 202, 43, 'purchase',   '2025-12-31 21:05:00'),
    (307, 203, 44, 'view',       '2025-12-31 23:59:59'),
    (308, 210, 45, 'view',       '2023-04-09 10:00:00'),
    (309, 210, 45, 'purchase',   '2023-04-09 10:07:00'),
    (310, 211, 46, 'view',       '2024-06-21 14:30:00'),
    (311, 211, 46, 'basket_add', '2024-06-21 14:32:00');
