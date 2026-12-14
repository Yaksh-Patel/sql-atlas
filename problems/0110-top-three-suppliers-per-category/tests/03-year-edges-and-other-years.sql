-- name: Year edges and other years
-- checks: An order at 23:59:59 on 31 December 2023 and one at 00:00 on 1 January 2025 are out; one at 00:00 on 1 January 2024, one in the evening of 31 December 2024 and one three quarters of a second before midnight that night are in. Supplier 33's big 2023 and 2025 orders would put it first if the year were ignored.
INSERT INTO products VALUES
    (300, 'Rattan pendant shade', 'lighting', 31, 45.00),
    (301, 'Brass desk lamp',      'lighting', 32, 79.00),
    (302, 'Paper star lantern',   'lighting', 33,  9.50),
    (303, 'Opal glass globe',     'lighting', 34, 38.00);

INSERT INTO orders VALUES
    (3001, 41, 'delivered', '2023-12-31 23:59:59'),
    (3002, 42, 'delivered', '2024-01-01 00:00:00'),
    (3003, 43, 'shipped',   '2024-12-31 21:40:00'),
    (3004, 44, 'delivered', '2025-01-01 00:00:00'),
    (3005, 45, 'delivered', '2024-06-03 13:15:00'),
    (3006, 46, 'delivered', '2023-04-22 10:30:00'),
    (3007, 47, 'shipped',   '2025-03-14 17:50:00'),
    (3008, 48, 'delivered', '2024-12-31 23:59:59.75');

INSERT INTO order_items VALUES
    (3001, 301,  3, 79.00),
    (3002, 300,  2, 45.00),
    (3003, 303,  4, 38.00),
    (3004, 300,  5, 45.00),
    (3005, 301,  1, 79.00),
    (3005, 302,  6,  9.50),
    (3006, 302, 30,  9.50),
    (3007, 302, 25,  9.50),
    (3008, 301,  1, 79.00);
