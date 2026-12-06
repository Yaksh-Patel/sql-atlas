-- name: End of the data
-- checks: A month with no revenue is 0.0 while it lies within the data, and NULL once it is after the last month with a payment; a cohort can recover after a quiet month.
INSERT INTO subscriptions VALUES
    (701, 61, 'basic',    '2025-07-08 19:00:00'),
    (702, 62, 'standard', '2025-08-19 20:00:00'),
    (703, 63, 'premium',  '2025-10-02 21:00:00'),
    (704, 64, 'basic',    '2025-09-25 18:30:00'),
    (705, 61, 'basic',    '2025-09-08 19:00:00');
INSERT INTO payments VALUES
    (9601, 701, '2025-07-08 19:00:00',  599),
    (9602, 702, '2025-08-19 20:00:00', 1099),
    (9603, 702, '2025-09-19 20:00:00', 1099),
    (9604, 702, '2025-10-19 20:00:00', 1099),
    (9605, 703, '2025-10-02 21:00:00', 1599),
    (9606, 704, '2025-09-25 18:30:00',  599),
    (9607, 705, '2025-09-08 19:00:00',  599);
