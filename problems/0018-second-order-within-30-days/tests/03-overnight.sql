-- name: Orders either side of midnight
-- checks: Days are counted between calendar dates: 23:30 one night to 00:15 the next morning is 1 day, not 0.
INSERT INTO orders VALUES
    (1000, 1, 'delivered', '2024-06-01 23:30:00'),
    (1001, 1, 'delivered', '2024-06-02 00:15:00'),
    (1002, 2, 'delivered', '2024-06-10 18:00:00'),
    (1003, 2, 'pending',   '2024-07-10 06:00:00'),
    (1004, 3, 'delivered', '2024-06-15 08:00:00'),
    (1005, 3, 'delivered', '2024-06-15 21:00:00');
