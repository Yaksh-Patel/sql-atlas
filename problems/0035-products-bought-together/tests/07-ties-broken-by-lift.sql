-- name: Ties broken by lift
-- checks: Among pairs with the same orders_together, the higher lift comes first even when its product ids are larger.
INSERT INTO orders VALUES
    (7001, 61, 'delivered'),
    (7002, 62, 'delivered'),
    (7003, 63, 'delivered'),
    (7004, 64, 'delivered'),
    (7005, 65, 'delivered'),
    (7006, 66, 'delivered'),
    (7007, 67, 'delivered'),
    (7008, 68, 'delivered'),
    (7009, 69, 'delivered'),
    (7010, 70, 'delivered');
INSERT INTO order_items VALUES
    (7001, 160, 1, 28.00),
    (7001, 161, 1, 10.00),
    (7002, 160, 1, 28.00),
    (7002, 161, 1, 10.00),
    (7003, 160, 1, 28.00),
    (7004, 160, 1, 28.00),
    (7005, 161, 1, 10.00),
    (7006, 162, 1, 85.00),
    (7006, 163, 1, 4.50),
    (7007, 162, 1, 85.00),
    (7007, 163, 1, 4.50),
    (7008, 164, 1, 36.00),
    (7008, 165, 1, 52.00),
    (7009, 164, 1, 36.00),
    (7009, 165, 1, 52.00),
    (7010, 160, 1, 28.00),
    (7010, 162, 1, 85.00);
