-- name: Orders with many lines
-- checks: Supplier 41 sells 90.00 over five lines of one unit in one order, supplier 42 sells 90.00 as 6 units on one line: units, not lines or orders, decide that tie. Supplier 43 has one big product and supplier 44 many small ones, so the supplier's total, not its best product, decides their places.
INSERT INTO products VALUES
    (400, 'Dotted A5 notebook',   'stationery', 41, 18.00),
    (401, 'Kraft gift tags (20)', 'stationery', 41, 18.00),
    (402, 'Washi tape trio',      'stationery', 41, 18.00),
    (403, 'Pencil tin',           'stationery', 41, 18.00),
    (404, 'Desk tidy',            'stationery', 41, 18.00),
    (405, 'Fountain pen, teal',   'stationery', 42, 15.00),
    (406, 'Leather journal',      'stationery', 43, 64.00),
    (407, 'Brass bookmark',       'stationery', 44,  7.00),
    (408, 'Letter writing set',   'stationery', 44, 12.00),
    (409, 'Recycled envelopes',   'stationery', 44,  4.50),
    (410, 'Wax seal kit',         'stationery', 44, 16.00);

INSERT INTO orders VALUES
    (4001, 51, 'delivered', '2024-02-02 09:00:00'),
    (4002, 52, 'shipped',   '2024-03-03 10:00:00'),
    (4003, 53, 'delivered', '2024-04-04 11:00:00'),
    (4004, 54, 'delivered', '2024-05-05 12:00:00'),
    (4005, 55, 'delivered', '2024-06-06 13:00:00');

INSERT INTO order_items VALUES
    (4001, 400, 1, 18.00),
    (4001, 401, 1, 18.00),
    (4001, 402, 1, 18.00),
    (4001, 403, 1, 18.00),
    (4001, 404, 1, 18.00),
    (4002, 405, 6, 15.00),
    (4003, 406, 2, 64.00),
    (4004, 407, 4,  7.00),
    (4004, 408, 3, 12.00),
    (4004, 409, 6,  4.50),
    (4005, 410, 3, 16.00),
    (4005, 407, 2,  7.00);
