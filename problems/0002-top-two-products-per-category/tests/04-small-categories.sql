-- name: Categories with one or two products
-- checks: A category with a single sold product returns it; a category with exactly two returns both.
INSERT INTO products VALUES
    (100, 'Fountain pen',  'stationery', 85.00),
    (110, 'Floor lamp',    'lighting',  140.00),
    (111, 'Lamp shade',    'lighting',   22.00);
INSERT INTO order_items VALUES
    (8001, 100, 1,  85.00),
    (8002, 110, 1, 140.00),
    (8003, 111, 2,  22.00),
    (8004, 100, 2,  80.00);
