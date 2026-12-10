-- name: Trials and refunds
-- checks: A subscriber is new in the month of their first charge, not the month the trial began; a trial cancelled before any charge counts for nothing, so a later first payment is new; refunds are left out, including one after the latest charge; and a one-month gap is churn then reactivation.
INSERT INTO subscriptions VALUES
    (600, 61, 'standard', '2024-07-20 11:11:00'),
    (601, 62, 'premium', '2024-08-05 09:00:00'),
    (602, 62, 'basic', '2024-09-21 15:20:00'),
    (603, 63, 'basic', '2024-07-28 22:00:00'),
    (604, 64, 'standard', '2024-07-30 13:00:00'),
    (605, 64, 'standard', '2024-10-01 08:45:00');

INSERT INTO payments VALUES
    (9505, 600, '2024-09-14 11:11:00', 1099),
    (9500, 603, '2024-10-03 22:00:00', 599),
    (9503, 602, '2024-09-21 15:20:00', 599),
    (9506, 600, '2024-08-14 11:11:00', 1099),
    (9502, 600, '2024-10-14 11:11:00', 1099),
    (9511, 603, '2024-09-03 22:00:00', 599),
    (9504, 603, '2024-09-06 10:00:00', -599),
    (9509, 605, '2024-10-01 08:45:00', 1099),
    (9507, 603, '2024-11-02 10:00:00', -599),
    (9501, 604, '2024-08-09 13:00:00', 1099),
    (9508, 602, '2024-10-21 15:20:00', 599),
    (9510, 603, '2024-08-03 22:00:00', 599);
