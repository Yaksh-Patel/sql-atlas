-- name: Supplier in two categories
-- checks: Supplier 81 makes stoneware for both kitchen and lighting. It comes first in kitchen, but its 60.00 of lighting sales are only fourth there; with its kitchen sales added in, it would wrongly top lighting too.
INSERT INTO products VALUES
    (800, 'Stoneware dinner plate',  'kitchen',  81, 25.00),
    (801, 'Stoneware side plate',    'kitchen',  81, 15.00),
    (802, 'Stoneware candle holder', 'lighting', 81, 20.00),
    (803, 'Linen napkins (4)',       'kitchen',  85, 30.00),
    (804, 'Glass carafe',            'kitchen',  86, 22.00),
    (805, 'Rattan lantern',          'lighting', 82, 40.00),
    (806, 'Fabric pendant shade',    'lighting', 83, 50.00),
    (807, 'Clip-on reading light',   'lighting', 84, 30.00);

INSERT INTO orders VALUES
    (8001, 91, 'delivered', '2024-01-20 11:00:00'),
    (8002, 92, 'shipped',   '2024-02-14 15:25:00'),
    (8003, 93, 'delivered', '2024-03-30 09:50:00'),
    (8004, 94, 'delivered', '2024-05-05 13:35:00'),
    (8005, 95, 'delivered', '2024-06-17 18:15:00');

INSERT INTO order_items VALUES
    (8001, 800, 12, 25.00),
    (8001, 801, 10, 15.00),
    (8001, 802,  2, 20.00),
    (8002, 803,  8, 30.00),
    (8003, 804,  5, 22.00),
    (8003, 805,  3, 40.00),
    (8004, 806,  2, 50.00),
    (8005, 807,  3, 30.00),
    (8005, 802,  1, 20.00);
