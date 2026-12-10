-- name: Three-way clash and duplicates
-- checks: Three appointments that all overlap give three pairs, each listed once with the lower id first; two identical bookings clash for their whole length; a fourth slot that overlaps only one of them adds one pair.
INSERT INTO appointments VALUES
    (5404, 1504, 140, 'completed', '2024-08-15 11:15:00', 30),
    (5401, 1501, 140, 'completed', '2024-08-15 10:00:00', 60),
    (5403, 1503, 140, 'completed', '2024-08-15 10:30:00', 60),
    (5402, 1502, 140, 'completed', '2024-08-15 10:15:00', 30),
    (5406, 1506, 141, 'scheduled', '2024-08-16 16:00:00', 45),
    (5405, 1505, 141, 'scheduled', '2024-08-16 16:00:00', 45);
