-- name: Failed orders would reshuffle
-- checks: Large cancelled, pending and returned orders: counted, the cancelled one would make supplier 24 first, the pending one would lift supplier 25 into the top three and the returned one would put supplier 23 ahead of supplier 22.
INSERT INTO products VALUES
    (200, 'Cast iron casserole',   'kitchen', 21, 89.00),
    (201, 'Bamboo steamer',        'kitchen', 22, 19.00),
    (202, 'Pestle and mortar',     'kitchen', 23, 26.00),
    (203, 'Ceramic oil bottle',    'kitchen', 24, 14.00),
    (204, 'Oven glove',            'kitchen', 25,  8.50);

INSERT INTO orders VALUES
    (2001, 31, 'delivered', '2024-01-15 10:00:00'),
    (2002, 32, 'shipped',   '2024-02-20 11:30:00'),
    (2003, 33, 'delivered', '2024-03-08 09:45:00'),
    (2004, 34, 'delivered', '2024-04-12 15:10:00'),
    (2005, 35, 'cancelled', '2024-05-01 18:20:00'),
    (2006, 36, 'pending',   '2024-12-28 12:00:00'),
    (2007, 37, 'returned',  '2024-06-19 14:05:00'),
    (2008, 38, 'shipped',   '2024-07-30 16:40:00');

INSERT INTO order_items VALUES
    (2001, 200,  4, 89.00),
    (2002, 201, 10, 19.00),
    (2003, 202,  6, 26.00),
    (2004, 203,  5, 14.00),
    (2005, 203, 40, 14.00),
    (2006, 204, 30,  8.50),
    (2007, 202,  2, 26.00),
    (2008, 204,  6,  8.50);
