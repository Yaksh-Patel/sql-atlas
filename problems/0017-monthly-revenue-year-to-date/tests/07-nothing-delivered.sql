-- name: Nothing delivered yet
-- checks: With no delivered orders at all the report is empty.
INSERT INTO orders VALUES
    (1000, 'pending',   48.00, '2025-05-02 10:00:00'),
    (1001, 'shipped',  129.00, '2025-05-20 12:30:00'),
    (1002, 'cancelled', 64.00, '2025-06-08 09:45:00'),
    (1003, 'shipped',   22.50, '2025-07-01 08:00:00');
