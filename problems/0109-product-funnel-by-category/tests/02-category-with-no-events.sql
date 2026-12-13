-- name: A category with no events
-- checks: Every garden product has no events at all: garden still has a row with its 3 products, zeros and a blank rate, listed last. Kitchen also has a product with no events.
INSERT INTO products VALUES
    (120, 'Galvanised watering can', 'garden',   28.00),
    (121, 'Twine dispenser',         'garden',    9.00),
    (122, 'Seed tin',                'garden',   14.50),
    (130, 'Salt pig',                'kitchen',  16.00),
    (131, 'Tea caddy',               'kitchen',  12.50),
    (132, 'Bread crock',             'kitchen',  38.00),
    (140, 'Glass bud vase lamp',     'lighting', 34.00),
    (141, 'Tin lantern',             'lighting', 19.00),
    (142, 'Opal globe shade',        'lighting', 52.00);

INSERT INTO product_events VALUES
    (58, 141, 22,   'view',       '2025-03-18 19:00:00'),
    (57, 141, 22,   'purchase',   '2025-03-18 19:12:00'),
    (56, 140, 31,   'view',       '2025-03-02 08:15:00'),
    (55, 142, 31,   'view',       '2025-03-02 08:20:00'),
    (54, 142, 31,   'basket_add', '2025-03-02 08:21:00'),
    (53, 142, 31,   'purchase',   '2025-03-02 08:30:00'),
    (52, 131, NULL, 'view',       '2025-06-11 12:00:00'),
    (51, 130, 17,   'view',       '2025-05-04 17:45:00'),
    (50, 130, 17,   'purchase',   '2025-05-04 17:49:00');
