-- name: Patients with one visit
-- checks: A single completed visit, one visit with two no-shows after it, one visit and a cancellation, and only bookings that never happened: none of them qualify, since one visit has no gap. Two visits 14 days apart do.
INSERT INTO appointments VALUES
    (6301, 1401, 140, 'completed', '2025-02-03 09:00:00'),
    (6302, 1402, 141, 'completed', '2025-02-03 10:00:00'),
    (6303, 1402, 141, 'no_show',   '2025-02-13 10:00:00'),
    (6304, 1402, 141, 'no_show',   '2025-02-24 10:00:00'),
    (6305, 1403, 142, 'cancelled', '2025-02-05 11:00:00'),
    (6306, 1403, 142, 'completed', '2025-02-10 11:00:00'),
    (6307, 1404, 140, 'cancelled', '2025-02-04 15:00:00'),
    (6308, 1404, 140, 'no_show',   '2025-02-18 15:00:00'),
    (6309, 1404, 140, 'scheduled', '2025-03-04 15:00:00'),
    (6310, 1405, 141, 'completed', '2025-02-06 13:30:00'),
    (6311, 1405, 141, 'completed', '2025-02-20 13:30:00');
