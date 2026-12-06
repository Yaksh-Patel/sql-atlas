-- name: Bundles holding only bundles
-- checks: Top-level bundles with no loose items at all, only other bundles: every price comes from opening the inner bundles.
INSERT INTO products VALUES
    (100, 'Terracotta pot',     'item',    6.40),
    (101, 'Seed packet',        'item',    1.95),
    (102, 'Twine ball',         'item',    2.60),
    (120, 'Herb starter',       'bundle', 11.00),
    (121, 'Potting kit',        'bundle', 10.00),
    (122, 'Windowsill garden',  'bundle', 30.00),
    (123, 'Allotment gift box', 'bundle', 75.00);
INSERT INTO bundle_components VALUES
    (120, 100, 1),
    (120, 101, 2),
    (121, 102, 1),
    (121, 100, 1),
    (122, 120, 2),
    (122, 121, 1),
    (123, 122, 2),
    (123, 121, 1);
