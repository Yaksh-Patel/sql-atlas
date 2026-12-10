-- name: Repeat buyers
-- checks: Visitors who ordered two or three times within a month; a touch inside the 30 days before each order serves every one of them, not just the first.
INSERT INTO touches VALUES
    (900301, 1301, 'search', '2025-08-01 10:00:00'),
    (900302, 1301, 'social', '2025-08-03 19:00:00'),
    (900303, 1301, 'email',  '2025-08-15 08:00:00'),
    (900304, 1302, 'video',  '2025-08-05 20:00:00');

INSERT INTO orders VALUES
    (80301, 1301, '2025-08-04 12:00:00', 40.00),
    (80302, 1301, '2025-08-10 12:00:00', 24.00),
    (80303, 1301, '2025-08-20 12:00:00', 36.00),
    (80304, 1302, '2025-08-06 09:00:00', 15.00),
    (80305, 1302, '2025-08-21 09:00:00', 15.00);
