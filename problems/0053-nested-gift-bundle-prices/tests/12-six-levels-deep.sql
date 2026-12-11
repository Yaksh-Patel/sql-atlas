-- name: Six levels deep
-- checks: Bundles nested six deep in a single line: the walk has to go all the way down, however many levels there are.
INSERT INTO products VALUES
    (100, 'Pressed-flower notecard', 'item',    1.50),
    (120, 'Stationer''s trunk',      'bundle', 60.00),
    (121, 'Desk drawer set',         'bundle', 55.00),
    (122, 'Letter writer''s case',   'bundle', 30.00),
    (123, 'Correspondence folio',    'bundle', 28.00),
    (124, 'Notecard sleeve trio',    'bundle', 12.00),
    (125, 'Notecard pair',           'bundle',  3.50);
INSERT INTO bundle_components VALUES
    (120, 121, 1),
    (121, 122, 2),
    (122, 123, 1),
    (123, 124, 1),
    (124, 125, 3),
    (125, 100, 2);
