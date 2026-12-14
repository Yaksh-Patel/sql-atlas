-- name: Time of day
-- checks: Gaps are calendar days between dates: 08:00 to 18:45 thirty dates later is 30 days (more than 30 days of hours) and in; 19:30 to 07:15 thirty-one dates later is 31 days (less than 31 days of hours) and out; an out-of-hours slot at 23:50 and one at 00:05 the next night are 1 day apart.
INSERT INTO appointments VALUES
    (6201, 1301, 130, 'completed', '2025-03-01 08:00:00'),
    (6202, 1301, 130, 'completed', '2025-03-31 18:45:00'),
    (6203, 1302, 131, 'completed', '2025-03-01 19:30:00'),
    (6204, 1302, 131, 'completed', '2025-04-01 07:15:00'),
    (6205, 1303, 132, 'completed', '2025-03-10 23:50:00'),
    (6206, 1303, 132, 'completed', '2025-03-11 00:05:00'),
    (6207, 1303, 132, 'completed', '2025-04-09 07:00:00'),
    (6208, 1304, 130, 'completed', '2025-03-01 00:00:00'),
    (6209, 1304, 130, 'completed', '2025-03-31 23:59:00'),
    (6210, 1305, 131, 'completed', '2025-05-01 20:45:00'),
    (6211, 1305, 131, 'completed', '2025-06-01 07:00:00'),
    (6212, 1305, 131, 'completed', '2025-06-10 07:00:00');
