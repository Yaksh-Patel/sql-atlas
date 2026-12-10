-- name: Months with only one kind of buyer
-- checks: A month with only returning buyers, a month with only new buyers and a month with no orders at all (no row): the zeros must be shown, not the month dropped.
INSERT INTO orders VALUES
    (5001, 41,  70.00, '2024-10-10 10:00:00'),
    (5002, 42,  35.00, '2024-11-11 11:00:00'),
    (5003, 41,  20.00, '2025-03-03 09:00:00'),
    (5004, 42,  44.00, '2025-03-20 17:30:00'),
    (5005, 43,  99.99, '2025-04-04 12:00:00'),
    (5006, 44,  15.00, '2025-04-12 19:45:00'),
    (5007, 43,  60.00, '2025-06-06 06:06:00'),
    (5008, 45,  82.00, '2025-06-16 14:00:00');
