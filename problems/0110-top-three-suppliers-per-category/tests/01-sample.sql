-- name: Sample
-- checks: The example data: suppliers 1 and 2 tie on kitchen sales and supplier 2 wins on units; an order with two lines from one supplier; supplier 3 sells in two categories; a cancelled, a pending and a returned order and orders from 2023 and 2025 that don't count; textiles has only two suppliers.
INSERT INTO products VALUES
    (100, 'Enamel colander',        'kitchen',  1, 18.00),
    (101, 'Beech chopping board',   'kitchen',  2, 24.00),
    (102, 'Stoneware mixing bowl',  'kitchen',  3, 21.00),
    (103, 'Copper whisk',           'kitchen',  4,  9.50),
    (104, 'Glass storage jar',      'kitchen',  2,  6.00),
    (110, 'Brass wall light',       'lighting', 5, 64.00),
    (111, 'Linen lamp shade',       'lighting', 6, 28.00),
    (112, 'Tea light holders (4)',  'lighting', 3,  8.00),
    (113, 'Rattan floor lamp',      'lighting', 7, 95.00),
    (120, 'Waffle hand towel',      'textiles', 8, 11.00),
    (121, 'Wool throw, rust',       'textiles', 9, 72.00);

INSERT INTO orders VALUES
    (1001,  4, 'delivered', '2024-02-10 10:15:00'),
    (1002,  9, 'shipped',   '2024-03-02 14:40:00'),
    (1003,  2, 'delivered', '2024-04-18 09:05:00'),
    (1004,  7, 'cancelled', '2024-05-07 19:22:00'),
    (1005,  4, 'delivered', '2024-06-11 08:30:00'),
    (1006, 12, 'shipped',   '2024-07-23 16:55:00'),
    (1007, 15, 'delivered', '2023-11-29 12:10:00'),
    (1008,  3, 'delivered', '2024-09-14 20:03:00'),
    (1009,  8, 'pending',   '2024-12-20 11:45:00'),
    (1010, 11, 'delivered', '2024-10-02 13:30:00'),
    (1011,  6, 'returned',  '2024-08-08 10:00:00'),
    (1012,  5, 'delivered', '2025-01-06 09:00:00');

INSERT INTO order_items VALUES
    (1001, 101,  3, 24.00),
    (1001, 104,  4,  6.00),
    (1002, 100,  8, 18.00),
    (1003, 103, 12,  9.50),
    (1003, 110,  2, 64.00),
    (1004, 102,  4, 21.00),
    (1005, 101,  2, 24.00),
    (1005, 111,  3, 28.00),
    (1006, 102,  5, 21.00),
    (1006, 112,  6,  8.00),
    (1007, 113,  1, 95.00),
    (1008, 113,  1, 95.00),
    (1008, 121,  1, 72.00),
    (1009, 120, 10, 11.00),
    (1010, 120,  6, 11.00),
    (1011, 111,  4, 28.00),
    (1012, 112, 10,  8.00);
