-- name: Products split over several lines
-- checks: An order with the same product on two or three lines counts once, both in orders_together and in the product's own order count.
INSERT INTO orders VALUES
    (2001, 11, 'delivered'),
    (2002, 12, 'delivered'),
    (2003, 13, 'delivered'),
    (2004, 14, 'delivered'),
    (2005, 15, 'delivered'),
    (2006, 16, 'delivered'),
    (2007, 17, 'delivered');
INSERT INTO order_items VALUES
    (2001, 110, 1, 35.00),
    (2001, 110, 1, 32.00),
    (2001, 110, 2, 30.00),
    (2001, 111, 1, 14.00),
    (2002, 110, 1, 35.00),
    (2002, 111, 1, 14.00),
    (2003, 112, 1, 9.50),
    (2003, 113, 1, 27.00),
    (2004, 112, 1, 9.50),
    (2004, 113, 1, 27.00),
    (2005, 114, 2, 16.00),
    (2005, 114, 1, 15.00),
    (2005, 115, 1, 40.00),
    (2006, 110, 1, 35.00),
    (2007, 113, 1, 27.00),
    (2007, 115, 1, 40.00);
