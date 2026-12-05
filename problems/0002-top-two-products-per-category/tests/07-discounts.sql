-- name: Discounted sales
-- checks: Revenue uses the price paid (order_items.unit_price), not the catalogue list_price.
INSERT INTO products VALUES
    (120, 'Alpaca blanket', 'textiles', 50.00),
    (121, 'Linen napkins',  'textiles', 30.00),
    (122, 'Silk pillowcase','textiles', 100.00),
    (123, 'Bath mat',       'textiles', 20.00);
INSERT INTO order_items VALUES
    (2001, 120, 2, 40.00),
    (2002, 121, 3, 30.00),
    (2003, 122, 1, 60.00),
    (2004, 123, 2, 20.00);
