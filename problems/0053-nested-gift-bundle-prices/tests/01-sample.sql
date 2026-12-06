-- name: Sample
-- checks: The example from the statement: bundles nested two deep, a nested bundle taken twice, an unpriced item and an empty bundle.
INSERT INTO products VALUES
    (100, 'Beeswax tealight',        'item',    1.20),
    (101, 'Linen napkin',            'item',    6.50),
    (102, 'Stoneware mug',           'item',    9.00),
    (103, 'Loose-leaf tea tin',      'item',    7.25),
    (104, 'Pressed-flower notecard', 'item',    2.40),
    (105, 'Brass candle snuffer',    'item',   14.00),
    (106, 'Hand-poured soy candle',  'item',    NULL),
    (110, 'Tea for two',             'bundle', 30.00),
    (111, 'Candlelit supper',        'bundle', 45.00),
    (112, 'Grand hamper',            'bundle', 95.00),
    (113, 'Notecard box',            'bundle',  8.00),
    (114, 'Writer''s retreat',       'bundle', 40.00),
    (115, 'Evening glow',            'bundle', 22.00),
    (116, 'Winter hamper',           'bundle', 60.00);
INSERT INTO bundle_components VALUES
    (110, 102, 2),
    (110, 103, 1),
    (111, 101, 4),
    (111, 100, 12),
    (111, 105, 1),
    (112, 110, 1),
    (112, 111, 1),
    (112, 104, 6),
    (113, 104, 5),
    (114, 113, 2),
    (114, 110, 1),
    (114, 104, 2),
    (115, 106, 1),
    (115, 100, 6);
