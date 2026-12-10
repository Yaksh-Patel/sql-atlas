-- name: Two orders at the same moment
-- checks: A customer's two earliest delivered orders share an ordered_at, and so do their two latest: the lower order_id is the first and the higher order_id is the latest, whatever order the rows are stored in.
INSERT INTO orders VALUES
    (1101, 12, 'delivered', 31.00, '2025-01-12 08:45:00'),
    (1105, 11, 'delivered', 40.00, '2025-02-03 10:00:00'),
    (1104, 11, 'delivered', 25.00, '2025-02-03 10:00:00'),
    (1106, 11, 'delivered', 55.00, '2025-03-15 14:20:00'),
    (1107, 12, 'delivered', 49.50, '2025-04-02 19:10:00'),
    (1109, 11, 'delivered', 75.00, '2025-05-20 18:30:00'),
    (1108, 11, 'delivered', 60.00, '2025-05-20 18:30:00'),
    (1110, 13, 'delivered', 22.40, '2025-06-11 07:55:00'),
    (1112, 13, 'delivered', 17.80, '2025-06-11 07:55:00');
