-- name: Equal sales, more units
-- checks: Equal sales at first place and at the third-place cut, each settled by units, and both times the lower supplier id has fewer units: places are never shared, the one with more units goes first, and fourth place gets nothing.
INSERT INTO products VALUES
    (500, 'Wool throw, oat',      'textiles', 51, 40.00),
    (501, 'Linen tea towel pair', 'textiles', 52, 12.00),
    (502, 'Jute doormat',         'textiles', 53, 20.00),
    (503, 'Cotton cushion cover', 'textiles', 54, 16.00),
    (504, 'Chunky knit blanket',  'textiles', 55, 30.00);

INSERT INTO orders VALUES
    (5001, 61, 'delivered', '2024-03-11 10:00:00'),
    (5002, 62, 'delivered', '2024-04-12 11:00:00'),
    (5003, 63, 'shipped',   '2024-05-13 12:00:00'),
    (5004, 64, 'delivered', '2024-06-14 13:00:00'),
    (5005, 65, 'delivered', '2024-07-15 14:00:00'),
    (5006, 66, 'shipped',   '2024-08-16 15:00:00');

INSERT INTO order_items VALUES
    (5001, 500,  6, 40.00),
    (5002, 501, 20, 12.00),
    (5003, 502,  8, 20.00),
    (5004, 503,  5, 16.00),
    (5005, 503,  5, 16.00),
    (5006, 504,  5, 30.00);
