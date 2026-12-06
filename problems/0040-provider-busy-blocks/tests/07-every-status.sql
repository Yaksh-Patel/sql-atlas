-- name: Scheduled, completed and no-show
-- checks: Upcoming (scheduled) and missed (no_show) appointments hold the clinician's time just like completed ones.
INSERT INTO appointments VALUES
    (5600, 1700, 114, 'no_show',   '2025-01-15 08:00:00', 30),
    (5601, 1701, 114, 'completed', '2025-01-15 08:15:00', 30),
    (5602, 1702, 114, 'scheduled', '2025-01-15 09:30:00', 45),
    (5603, 1703, 114, 'no_show',   '2025-01-15 10:00:00', 30),
    (5604, 1704, 114, 'cancelled', '2025-01-15 10:30:00', 30),
    (5605, 1705, 115, 'scheduled', '2025-02-03 13:00:00', 30),
    (5606, 1706, 115, 'scheduled', '2025-02-03 14:00:00', 30);
