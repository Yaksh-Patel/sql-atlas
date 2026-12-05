-- name: Quantity matters
-- checks: Revenue multiplies quantity by price: a cheap item sold in bulk can beat an expensive one sold once.
INSERT INTO products VALUES
    (110, 'Arc floor lamp',  'lighting', 90.00),
    (111, 'Tea-light holder','lighting', 15.00),
    (112, 'Bulb pack',       'lighting',  8.00),
    (113, 'Wall sconce',     'lighting', 65.00);
INSERT INTO order_items VALUES
    (1001, 110, 1, 90.00),
    (1002, 111, 4, 15.00),
    (1003, 111, 6, 15.00),
    (1004, 112, 12, 8.00),
    (1005, 113, 1, 65.00);
