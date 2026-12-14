-- name: Equal sales and units
-- checks: Garden has five suppliers tied on both sales and units, and a sixth with the same sales but fewer units: the three lowest supplier ids take the places and the rest get nothing. Kitchen has two suppliers tied on both at the third-place cut, and the lower id takes third.
INSERT INTO products VALUES
    (600, 'Galvanised watering can', 'garden',  64, 28.00),
    (601, 'Terracotta pot, large',   'garden',  61, 14.00),
    (602, 'Willow plant support',    'garden',  63, 14.00),
    (603, 'Seed tray set',           'garden',  62, 14.00),
    (604, 'Hand trowel',             'garden',  60, 14.00),
    (605, 'Twine on a spool',        'garden',  69, 14.00),
    (610, 'Olive wood spoon set',    'kitchen', 68, 18.50),
    (611, 'Enamel milk pan',         'kitchen', 66, 24.00),
    (612, 'Copper measuring cups',   'kitchen', 67, 24.00),
    (613, 'Stoneware butter dish',   'kitchen', 65, 20.00);

INSERT INTO orders VALUES
    (6001, 71, 'delivered', '2024-02-21 09:10:00'),
    (6002, 72, 'delivered', '2024-03-22 10:20:00'),
    (6003, 73, 'shipped',   '2024-04-23 11:30:00'),
    (6004, 74, 'delivered', '2024-05-24 12:40:00'),
    (6005, 75, 'delivered', '2024-06-25 13:50:00'),
    (6006, 76, 'shipped',   '2024-07-26 14:00:00'),
    (6007, 77, 'delivered', '2024-08-27 15:10:00'),
    (6008, 78, 'delivered', '2024-09-28 16:20:00'),
    (6009, 79, 'shipped',   '2024-10-29 17:30:00'),
    (6010, 80, 'delivered', '2024-11-30 18:40:00');

INSERT INTO order_items VALUES
    (6001, 600,  3, 28.00),
    (6002, 601,  6, 14.00),
    (6003, 602,  6, 14.00),
    (6004, 603,  6, 14.00),
    (6005, 610,  4, 18.50),
    (6006, 611,  2, 24.00),
    (6007, 612,  2, 24.00),
    (6008, 613, 10, 20.00),
    (6009, 604,  6, 14.00),
    (6010, 605,  6, 14.00);
