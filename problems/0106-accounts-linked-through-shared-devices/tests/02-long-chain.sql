-- name: Long chain
-- checks: Seven accounts in a chain, each sharing one device with the next, with the smallest id at one end: the far end is six links from it.
INSERT INTO device_logins VALUES
    (3104, 'dv-61aa07', '2025-02-10 20:00:00'),
    (3106, 'dv-61aa07', '2025-02-12 20:30:00'),
    (3106, 'dv-52bb16', '2025-01-21 19:10:00'),
    (3102, 'dv-52bb16', '2025-01-22 18:45:00'),
    (3102, 'dv-43cc25', '2024-12-05 17:20:00'),
    (3107, 'dv-43cc25', '2024-12-07 21:05:00'),
    (3107, 'dv-34dd34', '2024-11-11 16:00:00'),
    (3103, 'dv-34dd34', '2024-11-13 22:35:00'),
    (3103, 'dv-25ee43', '2024-10-01 09:15:00'),
    (3105, 'dv-25ee43', '2024-10-02 10:40:00'),
    (3105, 'dv-16ff52', '2024-09-18 13:30:00'),
    (3101, 'dv-16ff52', '2024-09-19 14:55:00');
