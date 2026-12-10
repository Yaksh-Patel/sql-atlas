-- name: Orders nobody touched
-- checks: Orders from visitors with no touches, from visitors whose only touches came later, and from shoppers with cookies blocked (NULL visitor_id) all land in the single NULL row.
INSERT INTO touches VALUES
    (900501, 1502, 'social', '2025-10-12 10:00:00'),
    (900502, 1503, 'email',  '2025-10-01 08:00:00');

INSERT INTO orders VALUES
    (80501, 1501, '2025-10-05 14:00:00', 27.00),
    (80502, 1502, '2025-10-06 14:00:00', 33.00),
    (80503, NULL, '2025-10-07 14:00:00', 41.50),
    (80504, NULL, '2025-10-08 14:00:00', 12.25),
    (80505, 1503, '2025-10-09 14:00:00', 64.00);
