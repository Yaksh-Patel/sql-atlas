-- name: Many touches in one channel
-- checks: An order with seven touches, five of them from email, so email takes five sevenths; shares that don't divide evenly still add up to the order.
INSERT INTO touches VALUES
    (900601, 1601, 'email',  '2025-11-01 08:00:00'),
    (900602, 1601, 'email',  '2025-11-03 08:00:00'),
    (900603, 1601, 'email',  '2025-11-05 08:00:00'),
    (900604, 1601, 'search', '2025-11-06 13:00:00'),
    (900605, 1601, 'email',  '2025-11-08 08:00:00'),
    (900606, 1601, 'email',  '2025-11-10 08:00:00'),
    (900607, 1601, 'video',  '2025-11-10 21:00:00'),
    (900608, 1602, 'search', '2025-11-09 10:00:00');

INSERT INTO orders VALUES
    (80601, 1601, '2025-11-11 19:30:00', 70.00),
    (80602, 1602, '2025-11-09 10:05:00', 16.00);
