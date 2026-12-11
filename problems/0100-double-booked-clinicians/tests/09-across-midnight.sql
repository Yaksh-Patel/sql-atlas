-- name: Across midnight
-- checks: A late slot that runs past midnight clashes with an early slot the next day (15 minutes shared), although the two start on different dates; slots at the same clock time on different days, and slots back to back across midnight, still don't clash.
INSERT INTO appointments VALUES
    (5801, 1801, 160, 'completed', '2025-03-10 23:40:00', 45),
    (5802, 1802, 160, 'scheduled', '2025-03-11 00:10:00', 30),
    (5803, 1803, 160, 'completed', '2025-03-11 23:40:00', 15),
    (5804, 1804, 161, 'completed', '2025-03-10 23:30:00', 30),
    (5805, 1805, 161, 'completed', '2025-03-11 00:00:00', 30);
