-- name: Bookings that never happened
-- checks: No-shows, cancellations and unmarked slots are not visits: they come before a first visit, in the middle of a long break, on the same day as a visit, and as a patient's only booking.
INSERT INTO appointments VALUES
    (6307, 1401, 101, 'no_show', '2024-10-01 09:00:00'),
    (6310, 1401, 101, 'completed', '2025-02-18 09:00:00'),
    (6337, 1402, 102, 'completed', '2024-06-03 13:00:00'),
    (6331, 1402, 102, 'cancelled', '2024-12-02 13:00:00'),
    (6340, 1402, 102, 'completed', '2025-02-19 13:00:00'),
    (6304, 1403, 103, 'completed', '2024-06-04 13:00:00'),
    (6319, 1403, 103, 'scheduled', '2025-01-28 13:00:00'),
    (6322, 1403, 103, 'completed', '2025-02-20 13:00:00'),
    (6301, 1404, 104, 'no_show', '2025-02-20 08:00:00'),
    (6325, 1404, 104, 'completed', '2025-02-20 16:00:00'),
    (6316, 1405, 105, 'no_show', '2025-03-04 10:00:00'),
    (6334, 1406, 106, 'completed', '2024-12-10 10:00:00'),
    (6313, 1406, 106, 'cancelled', '2025-03-05 10:00:00'),
    (6328, 1406, 106, 'completed', '2025-03-06 10:00:00');
