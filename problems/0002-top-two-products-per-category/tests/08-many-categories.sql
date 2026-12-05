-- name: One big category among many
-- checks: Ranking happens within each category; a high-revenue category must not crowd out the others.
INSERT INTO products VALUES
    (100, 'Copper pan set',  'kitchen',    400.00),
    (101, 'Stand mixer',     'kitchen',    350.00),
    (102, 'Knife block',     'kitchen',    180.00),
    (110, 'Pendant light',   'lighting',    95.00),
    (111, 'Reading lamp',    'lighting',    45.00),
    (120, 'Duvet cover',     'textiles',    75.00),
    (130, 'Notebook trio',   'stationery',  18.00),
    (131, 'Desk organiser',  'stationery',  26.00),
    (132, 'Washi tape set',  'stationery',   9.00),
    (140, 'Bird feeder',     'garden',      22.00);
INSERT INTO order_items VALUES
    (3001, 100, 2, 400.00),
    (3002, 101, 2, 350.00),
    (3003, 102, 3, 180.00),
    (3004, 110, 1,  95.00),
    (3005, 111, 1,  45.00),
    (3006, 120, 2,  75.00),
    (3007, 130, 4,  18.00),
    (3008, 131, 1,  26.00),
    (3009, 132, 5,   9.00),
    (3010, 140, 3,  22.00);
