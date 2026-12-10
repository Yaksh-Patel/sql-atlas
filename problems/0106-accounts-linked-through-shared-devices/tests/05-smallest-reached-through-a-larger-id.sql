-- name: Smallest id reached through a larger one
-- checks: 3310, 3320 and 3330 each share a device only with 3350, and 3305 shares one only with 3330, so every path to the smallest id, 3305, runs through larger ids.
INSERT INTO device_logins VALUES
    (3350, 'dv-5e0001', '2025-01-05 18:00:00'),
    (3310, 'dv-5e0001', '2025-01-06 19:00:00'),
    (3350, 'dv-5e0002', '2025-02-05 18:00:00'),
    (3320, 'dv-5e0002', '2025-02-06 19:00:00'),
    (3350, 'dv-5e0003', '2025-03-05 18:00:00'),
    (3330, 'dv-5e0003', '2025-03-06 19:00:00'),
    (3330, 'dv-5e0004', '2025-04-05 18:00:00'),
    (3305, 'dv-5e0004', '2025-04-06 19:00:00'),
    (3305, 'dv-5e0005', '2025-05-01 09:00:00');
