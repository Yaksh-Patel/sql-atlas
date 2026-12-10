-- name: Back within the month
-- checks: A subscriber who cancels and comes back in the same calendar month never left (two charges that month, MRR unchanged); one who misses only December churns in December and is reactivated in January.
INSERT INTO subscriptions VALUES
    (700, 71, 'standard', '2025-01-20 09:00:00'),
    (701, 71, 'standard', '2025-03-25 21:00:00'),
    (702, 72, 'basic', '2024-11-10 17:00:00'),
    (703, 72, 'basic', '2025-01-04 12:10:00'),
    (704, 73, 'premium', '2025-02-20 19:30:00');

INSERT INTO payments VALUES
    (9609, 703, '2025-02-04 12:10:00', 599),
    (9605, 704, '2025-04-27 19:30:00', 1599),
    (9603, 701, '2025-03-25 21:00:00', 1099),
    (9611, 700, '2025-03-03 09:00:00', 1099),
    (9608, 702, '2024-11-30 17:00:00', 599),
    (9610, 701, '2025-04-25 21:00:00', 1099),
    (9604, 703, '2025-01-04 12:10:00', 599),
    (9601, 703, '2025-03-04 12:10:00', 599),
    (9602, 704, '2025-03-27 19:30:00', 1599),
    (9606, 704, '2025-02-27 19:30:00', 1599),
    (9607, 700, '2025-02-03 09:00:00', 1099),
    (9600, 703, '2025-04-04 12:10:00', 599);
