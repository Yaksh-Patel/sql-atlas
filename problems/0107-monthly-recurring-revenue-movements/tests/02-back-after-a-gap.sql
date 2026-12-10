-- name: Back after a gap
-- checks: Two subscribers stop and come back on new subscriptions months later: they are reactivated, not new; a month in which nobody pays at all still has a row of zeros.
INSERT INTO subscriptions VALUES
    (200, 21, 'basic', '2024-10-25 09:00:00'),
    (201, 21, 'standard', '2025-03-10 17:30:00'),
    (202, 22, 'premium', '2024-11-02 20:00:00'),
    (203, 22, 'premium', '2025-04-22 20:15:00');

INSERT INTO payments VALUES
    (9101, 201, '2025-03-10 17:30:00', 1099),
    (9100, 203, '2025-04-22 20:15:00', 1599),
    (9104, 201, '2025-04-10 17:30:00', 1099),
    (9105, 202, '2024-11-02 20:00:00', 1599),
    (9103, 200, '2024-12-01 09:00:00', 599),
    (9102, 200, '2024-11-01 09:00:00', 599);
