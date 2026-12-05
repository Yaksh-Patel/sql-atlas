-- name: Follow-ups on day 14 and day 15
-- checks: Any time on the 14th calendar day after the missed slot is inside the window, even later in the day than the missed slot and across a month end; the 15th day is outside.
INSERT INTO appointments VALUES
    (5000, 1401, 100, 'no_show',   '2025-01-06 09:00:00'),
    (5001, 1401, 100, 'completed', '2025-01-20 15:30:00'),
    (5002, 1402, 100, 'no_show',   '2025-01-07 16:00:00'),
    (5003, 1402, 100, 'completed', '2025-01-22 08:00:00'),
    (5004, 1403, 101, 'no_show',   '2025-01-08 11:15:00'),
    (5005, 1403, 101, 'completed', '2025-01-22 08:30:00'),
    (5006, 1404, 101, 'no_show',   '2025-01-31 10:00:00'),
    (5007, 1404, 101, 'scheduled', '2025-02-14 17:45:00'),
    (5008, 1405, 102, 'no_show',   '2025-01-09 09:30:00'),
    (5009, 1405, 102, 'completed', '2025-01-23 09:30:00');
