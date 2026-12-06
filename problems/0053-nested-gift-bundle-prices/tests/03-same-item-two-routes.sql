-- name: The same item along several routes
-- checks: An item loose in a bundle and inside nested bundles, with the same count on every route: each route is a separate lot and all of them count.
INSERT INTO products VALUES
    (100, 'Olivewood spoon',  'item',    4.00),
    (101, 'Waffle tea towel', 'item',    5.50),
    (102, 'Oven glove',       'item',    8.25),
    (120, 'Baker''s basics',  'bundle',  8.50),
    (121, 'Washing-up kit',   'bundle', 12.00),
    (122, 'Kitchen starter',  'bundle', 22.00),
    (123, 'Spoon drawer',     'bundle', 15.00);
INSERT INTO bundle_components VALUES
    (120, 100, 1),
    (120, 101, 1),
    (121, 101, 1),
    (121, 102, 1),
    (122, 120, 1),
    (122, 121, 1),
    (122, 101, 1),
    (123, 120, 2),
    (123, 100, 2);
