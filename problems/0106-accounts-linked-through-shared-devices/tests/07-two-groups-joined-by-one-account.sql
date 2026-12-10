-- name: Two groups joined by one account
-- checks: Two groups of three that would be separate, until 3513 signs in on a device from each: all seven accounts become one group named 3501.
INSERT INTO device_logins VALUES
    (3501, 'dv-b0a001', '2025-01-03 18:00:00'),
    (3507, 'dv-b0a001', '2025-01-04 18:00:00'),
    (3507, 'dv-b0a002', '2025-01-05 18:00:00'),
    (3509, 'dv-b0a002', '2025-01-06 18:00:00'),
    (3503, 'dv-b0b001', '2025-02-03 18:00:00'),
    (3505, 'dv-b0b001', '2025-02-04 18:00:00'),
    (3505, 'dv-b0b002', '2025-02-05 18:00:00'),
    (3511, 'dv-b0b002', '2025-02-06 18:00:00'),
    (3513, 'dv-b0a002', '2025-06-20 22:10:00'),
    (3513, 'dv-b0b002', '2025-06-21 22:40:00');
