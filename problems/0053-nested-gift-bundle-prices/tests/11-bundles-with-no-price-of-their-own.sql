-- name: Bundles with no price of their own
-- checks: A bundle's own list_price plays no part, blank or not: a bundle that hasn't been given a selling price is still priced from its contents and doesn't make the bundles holding it unknown.
INSERT INTO products VALUES
    (100, 'Beeswax tealight',  'item',    1.20),
    (101, 'Linen napkin',      'item',    6.50),
    (110, 'Tealight sleeve',   'bundle',  NULL),
    (111, 'Table for two',     'bundle', 24.00),
    (112, 'Mystery box',       'bundle',  NULL);
INSERT INTO bundle_components VALUES
    (110, 100, 6),
    (111, 110, 2),
    (111, 101, 2);
