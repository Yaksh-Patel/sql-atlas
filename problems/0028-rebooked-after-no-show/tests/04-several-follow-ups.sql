-- name: Several follow-ups in the window
-- checks: A no-show with three later appointments in the window gives one row, for the earliest; a follow-up that was itself missed gets its own row.
INSERT INTO appointments VALUES
    (5000, 1301, 100, 'no_show',   '2023-11-06 09:15:00'),
    (5001, 1301, 100, 'no_show',   '2023-11-09 09:15:00'),
    (5002, 1301, 100, 'completed', '2023-11-13 09:15:00'),
    (5003, 1301, 100, 'completed', '2023-11-17 09:15:00'),
    (5004, 1302, 103, 'no_show',   '2023-11-07 13:00:00'),
    (5005, 1302, 103, 'completed', '2023-11-08 13:00:00'),
    (5006, 1302, 103, 'completed', '2023-11-20 13:00:00');
