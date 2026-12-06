-- name: Four levels deep
-- checks: Bundles nested four deep, each taken more than once: quantities must multiply all the way down, and nested bundles are opened, not priced at their own list_price.
INSERT INTO products VALUES
    (100, 'Enamel pin',         'item',     3.50),
    (101, 'Gift tag',           'item',     0.45),
    (102, 'Ribbon spool',       'item',     2.10),
    (120, 'Pin pair',           'bundle',   6.00),
    (121, 'Pin quartet',        'bundle',  15.00),
    (122, 'Pin box',            'bundle',  48.00),
    (123, 'Shop counter case',  'bundle',  90.00);
INSERT INTO bundle_components VALUES
    (123, 122, 2),
    (122, 121, 3),
    (122, 101, 4),
    (121, 120, 2),
    (121, 102, 1),
    (120, 100, 2),
    (120, 101, 2);
