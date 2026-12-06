-- name: Cancelled appointments
-- checks: Cancelled slots hold no time: one that would bridge two blocks doesn't join them, one that would stretch a block doesn't, and a day with only cancelled slots has no row.
INSERT INTO appointments VALUES
    (5300, 1400, 107, 'completed', '2024-03-04 09:00:00', 30),
    (5301, 1401, 107, 'cancelled', '2024-03-04 09:15:00', 60),
    (5302, 1402, 107, 'completed', '2024-03-04 10:15:00', 30),
    (5303, 1403, 107, 'completed', '2024-03-04 14:00:00', 30),
    (5304, 1404, 107, 'cancelled', '2024-03-04 14:00:00', 90),
    (5305, 1405, 107, 'cancelled', '2024-03-05 09:00:00', 30),
    (5306, 1406, 107, 'cancelled', '2024-03-05 10:00:00', 45),
    (5307, 1407, 108, 'cancelled', '2024-03-04 11:00:00', 30),
    (5308, 1408, 108, 'scheduled', '2025-03-04 11:00:00', 30);
