-- name: Another appointment at the same moment
-- checks: A rebooking must be strictly later: another appointment of the same patient and provider at exactly the same moment as the no-show (a double booking, or a second no-show) is not one.
INSERT INTO appointments VALUES
    (6000, 1201, 100, 'no_show',   '2024-10-07 09:00:00'),
    (6001, 1201, 100, 'completed', '2024-10-07 09:00:00'),
    (6002, 1201, 100, 'completed', '2024-10-10 09:00:00'),
    (6003, 1202, 101, 'no_show',   '2024-10-08 14:30:00'),
    (6004, 1202, 101, 'scheduled', '2024-10-08 14:30:00'),
    (6005, 1203, 102, 'no_show',   '2024-10-09 11:00:00'),
    (6006, 1203, 102, 'no_show',   '2024-10-09 11:00:00');
