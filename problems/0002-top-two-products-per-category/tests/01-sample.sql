-- name: Sample
-- checks: The example from the statement, including a tie for second place in kitchen.
INSERT INTO products VALUES
    (100, 'Cast-iron skillet', 'kitchen',  45.00),
    (101, 'Chef knife',        'kitchen',  60.00),
    (102, 'Spice rack',        'kitchen',  25.00),
    (103, 'Herb scissors',     'kitchen',  12.00),
    (110, 'Brass desk lamp',   'lighting', 80.00),
    (111, 'Paper lantern',     'lighting', 18.00),
    (112, 'Bedside lamp',      'lighting', 40.00),
    (120, 'Linen throw',       'textiles', 55.00),
    (121, 'Wool cushion',      'textiles', 30.00),
    (122, 'Tea towel set',     'textiles', 15.00);
INSERT INTO order_items VALUES
    (5001, 100, 2, 45.00),
    (5001, 101, 2, 60.00),
    (5002, 100, 1, 45.00),
    (5003, 102, 4, 25.00),
    (5004, 102, 1, 20.00),
    (5004, 103, 3, 12.00),
    (5005, 110, 1, 80.00),
    (5005, 111, 5, 18.00),
    (5006, 110, 1, 72.00),
    (5007, 112, 2, 40.00),
    (5007, 120, 1, 55.00),
    (5008, 121, 2, 30.00),
    (5009, 122, 3, 15.00);
