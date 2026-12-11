-- name: Two touches at the same moment
-- checks: Two email touches of one visitor logged at the same second are two touches and two shares: email gets two thirds of the order, search one third.
INSERT INTO touches VALUES
    (900901, 1901, 'email',  '2025-09-20 08:00:00'),
    (900902, 1901, 'email',  '2025-09-20 08:00:00'),
    (900903, 1901, 'search', '2025-09-22 12:00:00');
INSERT INTO orders VALUES
    (80901, 1901, '2025-09-25 10:00:00', 90.00);
