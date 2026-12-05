-- name: Products that never sold
-- checks: Unsold products have no revenue and are left out; they must not take a top place.
INSERT INTO products VALUES
    (100, 'Pasta maker',      'kitchen',  70.00),
    (101, 'Mortar and pestle','kitchen',  30.00),
    (102, 'Cake stand',       'kitchen',  35.00),
    (103, 'Butter dish',      'kitchen',  14.00),
    (120, 'Quilted runner',   'textiles', 28.00),
    (121, 'Velvet cushion',   'textiles', 32.00);
INSERT INTO order_items VALUES
    (9001, 100, 1, 70.00),
    (9002, 101, 1, 30.00),
    (9003, 103, 1, 14.00),
    (9004, 120, 2, 28.00);
