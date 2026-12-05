-- name: Several campaigns not billed yet
-- checks: Campaigns with NULL spend are left out of the average, not counted as 0.
INSERT INTO campaigns VALUES
    (1, 'Compost bin offer',    'display', '2025-02-03',  600.00),
    (2, 'Watering can bundle',  'email',   '2025-03-10',  900.00),
    (3, 'Autumn bulbs',         'search',  '2025-08-25', 2400.00),
    (4, 'Frost cloth reminder', 'email',   '2025-11-03', NULL),
    (5, 'Christmas cacti',      'social',  '2025-11-24', NULL),
    (6, 'Holiday gift cards',   'video',   '2025-12-01', NULL);
