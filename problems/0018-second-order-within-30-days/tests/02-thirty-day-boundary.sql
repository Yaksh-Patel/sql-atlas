-- name: The 30-day boundary
-- checks: Exactly 30 calendar days qualifies and 31 doesn't, whatever the times of day; also across a leap February and New Year.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2024-01-10 09:00:00'),
    (1001, 1, 'delivered', '2024-02-09 18:00:00'),
    (1002, 2, 'delivered', '2024-01-15 20:00:00'),
    (1003, 2, 'delivered', '2024-02-15 08:00:00'),
    (1004, 3, 'delivered', '2024-02-01 00:00:00'),
    (1005, 3, 'shipped',   '2024-03-02 00:00:00'),
    (1006, 4, 'delivered', '2023-12-20 12:00:00'),
    (1007, 4, 'delivered', '2024-01-19 12:00:00'),
    (1008, 5, 'delivered', '2023-02-01 10:00:00'),
    (1009, 5, 'delivered', '2023-03-04 10:00:00');
