-- name: Several visits in a day
-- checks: Two and three visits on a first day, on a return day and on a regular day, and two in the last visit day before a break: each date counts once.
INSERT INTO appointments VALUES
    (6228, 1301, 106, 'completed', '2025-01-21 09:00:00'),
    (6237, 1301, 106, 'completed', '2025-01-21 09:45:00'),
    (6216, 1301, 106, 'completed', '2025-01-21 15:00:00'),
    (6225, 1302, 100, 'completed', '2024-04-08 10:00:00'),
    (6240, 1302, 100, 'completed', '2025-01-22 10:00:00'),
    (6231, 1302, 100, 'completed', '2025-01-22 11:30:00'),
    (6201, 1303, 101, 'completed', '2024-12-20 10:00:00'),
    (6234, 1303, 101, 'completed', '2025-01-23 10:00:00'),
    (6207, 1303, 101, 'completed', '2025-01-23 16:15:00'),
    (6222, 1304, 102, 'completed', '2024-05-02 08:30:00'),
    (6219, 1304, 102, 'completed', '2024-05-02 12:00:00'),
    (6204, 1304, 102, 'completed', '2025-01-24 08:30:00'),
    (6213, 1305, 103, 'completed', '2025-01-24 14:00:00'),
    (6210, 1305, 103, 'completed', '2025-01-24 14:00:00');
