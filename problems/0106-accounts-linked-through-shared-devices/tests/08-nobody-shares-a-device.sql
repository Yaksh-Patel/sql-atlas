-- name: Nobody shares a device
-- checks: Every account signs in only on devices of its own, so there are no groups and the result is empty.
INSERT INTO device_logins VALUES
    (3601, 'dv-e00101', '2025-01-01 12:00:00'),
    (3601, 'dv-e00102', '2025-02-01 12:00:00'),
    (3602, 'dv-e00201', '2025-01-15 12:00:00'),
    (3603, 'dv-e00301', '2025-03-01 12:00:00'),
    (3604, 'dv-e00401', '2025-03-20 12:00:00'),
    (3604, 'dv-e00402', '2025-04-02 12:00:00');
