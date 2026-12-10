-- name: Year edges
-- checks: An order one second before 2025 makes its customer returning on 1 January; orders late on 31 December 2025 are in December: catches a BETWEEN that stops at midnight on the last day.
INSERT INTO orders VALUES
    (4001, 31,  50.00, '2024-12-31 23:59:59'),
    (4002, 31,  22.00, '2025-01-01 00:00:00'),
    (4003, 32,  64.00, '2025-01-01 00:00:00'),
    (4004, 33,  18.25, '2025-01-15 12:00:00'),
    (4005, 33,  90.00, '2025-12-31 09:30:00'),
    (4006, 34, 140.00, '2025-12-31 23:45:00'),
    (4007, 35,  33.00, '2025-11-20 10:00:00'),
    (4008, 35,  41.00, '2025-12-31 18:20:00'),
    (4009, 36,  27.50, '2025-12-02 08:00:00');
