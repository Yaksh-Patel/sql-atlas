-- name: No-shows, cancellations and unmarked slots
-- checks: Only completed appointments are visits: a no-show or an unmarked past slot inside a 46-day gap doesn't bridge it, a no-show 73 days after the last visit doesn't break a run, and a cancellation between visits changes nothing.
INSERT INTO appointments VALUES
    (6501, 1701, 170, 'completed', '2025-05-05 09:00:00'),
    (6502, 1701, 170, 'no_show',   '2025-05-25 09:00:00'),
    (6503, 1701, 170, 'completed', '2025-06-20 09:00:00'),
    (6504, 1702, 171, 'completed', '2025-05-05 10:00:00'),
    (6505, 1702, 171, 'completed', '2025-05-30 10:00:00'),
    (6506, 1702, 171, 'scheduled', '2025-06-20 10:00:00'),
    (6507, 1702, 171, 'completed', '2025-07-15 10:00:00'),
    (6508, 1703, 172, 'completed', '2025-05-05 11:00:00'),
    (6509, 1703, 172, 'cancelled', '2025-05-20 11:00:00'),
    (6510, 1703, 172, 'completed', '2025-06-01 11:00:00'),
    (6511, 1704, 170, 'completed', '2025-05-05 14:00:00'),
    (6512, 1704, 170, 'completed', '2025-05-20 14:00:00'),
    (6513, 1704, 170, 'no_show',   '2025-08-01 14:00:00'),
    (6514, 1705, 171, 'cancelled', '2025-04-01 15:00:00'),
    (6515, 1705, 171, 'completed', '2025-05-12 15:00:00'),
    (6516, 1705, 171, 'completed', '2025-06-02 15:00:00');
