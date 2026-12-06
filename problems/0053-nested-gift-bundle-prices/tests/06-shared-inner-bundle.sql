-- name: One inner bundle in several others
-- checks: A small bundle used by several bigger ones in different quantities, and again inside a bundle of bundles: each parent multiplies its own count.
INSERT INTO products VALUES
    (100, 'Glass preserving jar', 'item',     3.20),
    (101, 'Wax seal',             'item',     1.15),
    (102, 'Kraft label',          'item',     0.30),
    (120, 'Preserving trio',      'bundle',  12.00),
    (121, 'Pantry gift',          'bundle',  25.00),
    (122, 'Market stall pack',    'bundle', 120.00),
    (123, 'Wholesale crate',      'bundle', 500.00);
INSERT INTO bundle_components VALUES
    (120, 100, 3),
    (120, 101, 3),
    (120, 102, 3),
    (121, 120, 2),
    (122, 120, 10),
    (122, 102, 20),
    (123, 122, 4),
    (123, 121, 1);
