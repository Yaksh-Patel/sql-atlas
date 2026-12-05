-- name: Three-way tie for second place
-- checks: Every product tied at the second revenue level is returned, not just one or two of them.
INSERT INTO products VALUES
    (100, 'Raised planter',   'garden', 200.00),
    (101, 'Watering can',     'garden',  30.00),
    (102, 'Pruning shears',   'garden',  50.00),
    (103, 'Kneeling pad',     'garden',  25.00),
    (104, 'Seed tray set',    'garden',  10.00);
INSERT INTO order_items VALUES
    (7001, 100, 1, 200.00),
    (7002, 101, 5,  30.00),
    (7003, 102, 3,  50.00),
    (7004, 103, 6,  25.00),
    (7005, 104, 2,  10.00);
