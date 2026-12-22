-- name: Half a year by the calendar
-- checks: Breaks that come close to six calendar months: 180 days is a return though six months have not passed, and a steady patient whose first visit was over 180 days ago is regular.
INSERT INTO appointments VALUES
    (6725, 1801, 102, 'completed', '2024-09-01 10:00:00'),
    (6719, 1801, 102, 'completed', '2025-02-28 10:00:00'),
    (6710, 1802, 103, 'completed', '2024-08-31 10:00:00'),
    (6734, 1802, 103, 'completed', '2025-02-27 10:00:00'),
    (6701, 1803, 104, 'completed', '2024-07-17 10:00:00'),
    (6731, 1803, 104, 'completed', '2025-01-13 10:00:00'),
    (6704, 1804, 105, 'completed', '2024-07-18 10:00:00'),
    (6707, 1804, 105, 'completed', '2025-01-13 10:00:00'),
    (6713, 1805, 106, 'completed', '2024-06-10 10:00:00'),
    (6716, 1805, 106, 'completed', '2024-09-10 10:00:00'),
    (6728, 1805, 106, 'completed', '2024-12-10 10:00:00'),
    (6722, 1805, 106, 'completed', '2025-03-10 10:00:00');
