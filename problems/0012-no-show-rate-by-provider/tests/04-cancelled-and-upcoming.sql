-- name: Many cancellations and future bookings
-- checks: Cancelled and still-scheduled appointments are in neither part of the rate.
INSERT INTO appointments VALUES
    (5000, 1050, 100, 'no_show',   '2025-04-01 09:00:00'),
    (5001, 1051, 100, 'completed', '2025-04-01 09:30:00'),
    (5002, 1052, 100, 'cancelled', '2025-04-02 09:00:00'),
    (5003, 1053, 100, 'cancelled', '2025-04-02 09:30:00'),
    (5004, 1054, 100, 'cancelled', '2025-04-03 09:00:00'),
    (5005, 1055, 100, 'scheduled', '2025-05-06 09:00:00'),
    (5006, 1056, 101, 'completed', '2025-04-01 15:00:00'),
    (5007, 1057, 101, 'completed', '2025-04-02 15:00:00'),
    (5008, 1058, 101, 'completed', '2025-04-03 15:00:00'),
    (5009, 1059, 101, 'no_show',   '2025-04-04 15:00:00'),
    (5010, 1060, 101, 'scheduled', '2025-05-01 15:00:00'),
    (5011, 1061, 101, 'scheduled', '2025-05-02 15:00:00'),
    (5012, 1062, 101, 'scheduled', '2025-05-05 15:00:00'),
    (5013, 1063, 101, 'scheduled', '2025-05-06 15:00:00');
