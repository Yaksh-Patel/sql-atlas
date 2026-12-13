-- name: Other event types
-- checks: Wishlist adds are not views: garden's only 2025 events are wishlist adds, so it has 0 viewed and a blank rate, and a kitchen product only wishlisted in 2025 is not viewed.
INSERT INTO products VALUES
    (600, 'Trowel and fork set', 'garden',  24.00),
    (601, 'Willow plant support', 'garden', 12.00),
    (610, 'Spice rack',          'kitchen', 32.00),
    (611, 'Herb scissors',       'kitchen', 11.00),
    (612, 'Butter churn',        'kitchen', 58.00),
    (613, 'Jam funnel',          'kitchen',  6.00);

INSERT INTO product_events VALUES
    (40, 600, 81, 'wishlist_add', '2025-04-14 08:00:00'),
    (41, 601, 82, 'wishlist_add', '2025-04-15 09:00:00'),
    (42, 601, 82, 'wishlist_add', '2025-04-16 09:00:00'),
    (43, 600, 83, 'view',         '2024-10-01 10:00:00'),
    (44, 610, 84, 'view',         '2025-02-20 13:00:00'),
    (45, 610, 84, 'wishlist_add', '2025-02-20 13:01:00'),
    (46, 610, 84, 'purchase',     '2025-02-20 13:15:00'),
    (47, 611, 85, 'wishlist_add', '2025-03-03 17:00:00'),
    (48, 611, 85, 'wishlist_add', '2025-03-09 17:00:00'),
    (49, 612, 86, 'view',         '2025-05-05 12:00:00'),
    (39, 612, 86, 'wishlist_add', '2025-05-05 12:02:00'),
    (38, 613, 87, 'view',         '2025-07-01 09:00:00'),
    (37, 613, 87, 'basket_add',   '2025-07-01 09:01:00');
