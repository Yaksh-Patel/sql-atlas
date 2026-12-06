-- name: Unpriced items
-- checks: An item with no price makes its bundle NULL and every bundle above it NULL too, even when everything else is priced; bundles without one are unaffected.
INSERT INTO products VALUES
    (100, 'Seagrass basket',  'item',    NULL),
    (101, 'Linen throw',      'item',   38.00),
    (102, 'Cushion cover',    'item',   16.50),
    (103, 'Woven placemat',   'item',    NULL),
    (120, 'Snug set',         'bundle', 60.00),
    (121, 'Basket of comfort','bundle', 45.00),
    (122, 'Living room edit', 'bundle', 95.00),
    (123, 'Lazy Sunday',      'bundle', 115.00),
    (124, 'Placemat four',    'bundle', 20.00);
INSERT INTO bundle_components VALUES
    (120, 101, 1),
    (120, 102, 2),
    (121, 100, 1),
    (121, 101, 1),
    (122, 120, 1),
    (122, 121, 1),
    (123, 120, 2),
    (124, 103, 4);
