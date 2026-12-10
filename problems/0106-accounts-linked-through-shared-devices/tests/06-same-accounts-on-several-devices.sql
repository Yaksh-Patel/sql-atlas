-- name: Same accounts on several devices
-- checks: A console shared by six accounts, two of which also share a phone and a tablet (the same link found three times), and an account on a device of its own.
INSERT INTO device_logins VALUES
    (3418, 'dv-c0ffee', '2024-12-24 18:00:00'),
    (3403, 'dv-c0ffee', '2024-12-25 09:15:00'),
    (3411, 'dv-c0ffee', '2024-12-25 09:40:00'),
    (3407, 'dv-c0ffee', '2024-12-25 10:05:00'),
    (3415, 'dv-c0ffee', '2024-12-26 14:30:00'),
    (3409, 'dv-c0ffee', '2025-01-02 16:50:00'),
    (3403, 'dv-7ab301', '2025-01-10 20:00:00'),
    (3411, 'dv-7ab301', '2025-01-11 20:00:00'),
    (3411, 'dv-7ab302', '2025-02-10 20:00:00'),
    (3403, 'dv-7ab302', '2025-02-11 20:00:00'),
    (3401, 'dv-9f0e1d', '2025-03-15 21:20:00');
