-- name: Empty bundles
-- checks: A bundle with no components, one holding only empty bundles, and one holding an empty bundle next to items: the first two cost 0 and still get a row.
INSERT INTO products VALUES
    (100, 'Ceramic coaster',      'item',    3.75),
    (101, 'Cork trivet',          'item',    6.20),
    (110, 'Spring hamper',        'bundle', 35.00),
    (111, 'Autumn hamper',        'bundle', 35.00),
    (112, 'Seasonal hamper trio', 'bundle', 99.00),
    (113, 'Table top set',        'bundle', 18.00),
    (114, 'Coaster stack',        'bundle', 12.00);
INSERT INTO bundle_components VALUES
    (112, 110, 1),
    (112, 111, 2),
    (113, 110, 1),
    (113, 100, 3),
    (113, 101, 1),
    (114, 100, 4);
