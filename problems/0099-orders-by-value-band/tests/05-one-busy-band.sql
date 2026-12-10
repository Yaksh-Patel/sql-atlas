-- name: Every order in one band
-- checks: Six orders, all between 50.00 and 74.99: eight of the nine bands are empty and must still show 0.
INSERT INTO orders VALUES
    (1401, 71, 54.20, '2025-08-11 09:30:00'),
    (1402, 72, 68.00, '2025-08-11 12:45:00'),
    (1403, 73, 50.00, '2025-08-12 10:10:00'),
    (1404, 74, 72.15, '2025-08-13 14:20:00'),
    (1405, 71, 59.95, '2025-08-14 08:55:00'),
    (1406, 75, 74.99, '2025-08-15 17:05:00');
