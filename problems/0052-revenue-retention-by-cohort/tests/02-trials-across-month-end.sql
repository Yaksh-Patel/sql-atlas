-- name: Trials that end in the next month
-- checks: The cohort is the month of the first payment, not the month the subscription (and its free trial) started; a viewer who never paid is in no cohort.
INSERT INTO subscriptions VALUES
    (201, 11, 'standard', '2025-05-28 20:00:00'),
    (202, 12, 'basic',    '2025-05-03 09:15:00'),
    (203, 13, 'premium',  '2025-05-30 22:40:00'),
    (204, 14, 'premium',  '2025-06-25 19:00:00'),
    (205, 15, 'basic',    '2025-06-02 07:30:00');
INSERT INTO payments VALUES
    (9101, 201, '2025-06-11 20:00:00', 1099),
    (9102, 201, '2025-07-11 20:00:00', 1099),
    (9103, 201, '2025-08-11 20:00:00', 1099),
    (9104, 202, '2025-05-17 09:15:00',  599),
    (9105, 202, '2025-06-17 09:15:00',  599),
    (9106, 204, '2025-07-09 19:00:00', 1599),
    (9107, 204, '2025-08-09 19:00:00', 1599),
    (9108, 205, '2025-06-16 07:30:00',  599),
    (9109, 205, '2025-07-16 07:30:00',  599),
    (9110, 205, '2025-08-16 07:30:00',  599);
