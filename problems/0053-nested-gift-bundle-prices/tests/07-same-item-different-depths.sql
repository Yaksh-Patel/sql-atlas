-- name: The same count at different depths
-- checks: An item two loose in a bundle and two again through a nested bundle, two levels apart: the rows look identical, and both lots count.
INSERT INTO products VALUES
    (100, 'Dip pen nib',        'item',    1.80),
    (101, 'Ink bottle',         'item',    7.40),
    (102, 'Blotting card',      'item',    0.95),
    (120, 'Nib wallet',         'bundle',  3.00),
    (121, 'Starter ink set',    'bundle', 10.00),
    (122, 'Calligraphy chest',  'bundle', 30.00);
INSERT INTO bundle_components VALUES
    (120, 100, 2),
    (121, 120, 1),
    (121, 101, 1),
    (122, 121, 1),
    (122, 100, 2),
    (122, 102, 2);
