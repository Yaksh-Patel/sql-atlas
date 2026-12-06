-- name: Double bookings and nested slots
-- checks: Identical slots and slots wholly inside a longer one count their shared time once, in both the total and the longest block.
INSERT INTO appointments VALUES
    (5400, 1500, 109, 'completed', '2024-11-18 10:00:00', 30),
    (5401, 1501, 109, 'completed', '2024-11-18 10:00:00', 30),
    (5402, 1502, 109, 'no_show',   '2024-11-18 10:00:00', 30),
    (5403, 1503, 109, 'completed', '2024-11-18 11:00:00', 60),
    (5404, 1504, 109, 'completed', '2024-11-18 11:15:00', 30),
    (5405, 1505, 109, 'completed', '2024-11-18 11:15:00', 15),
    (5406, 1506, 109, 'completed', '2024-11-18 11:30:00', 30),
    (5407, 1507, 110, 'completed', '2024-11-18 15:00:00', 45),
    (5408, 1508, 110, 'completed', '2024-11-18 15:00:00', 45);
