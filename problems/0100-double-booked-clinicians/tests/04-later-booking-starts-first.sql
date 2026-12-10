-- name: Later booking starts first
-- checks: The appointment with the higher id often starts earlier: a long session booked after the short slots inside it, and a slot that starts before an earlier booking and runs into it.
INSERT INTO appointments VALUES
    (5301, 1401, 130, 'completed', '2025-01-20 10:00:00', 15),
    (5302, 1402, 130, 'completed', '2025-01-20 10:30:00', 30),
    (5303, 1403, 130, 'completed', '2025-01-20 09:30:00', 120),
    (5304, 1404, 131, 'completed', '2025-01-21 15:00:00', 60),
    (5305, 1405, 131, 'completed', '2025-01-21 14:15:00', 60),
    (5306, 1406, 131, 'completed', '2025-01-21 13:00:00', 30);
