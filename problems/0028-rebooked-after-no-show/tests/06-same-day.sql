-- name: Rebooked the same day
-- checks: A later slot on the same day counts, with days_later 0; the no-show is never its own rebooking, and a leap day is counted.
INSERT INTO appointments VALUES
    (5000, 1501, 100, 'no_show',   '2024-02-28 09:00:00'),
    (5001, 1501, 100, 'completed', '2024-02-28 16:45:00'),
    (5002, 1502, 100, 'no_show',   '2024-02-28 10:30:00'),
    (5003, 1503, 101, 'no_show',   '2024-02-29 13:00:00'),
    (5004, 1503, 101, 'completed', '2024-03-14 13:00:00'),
    (5005, 1504, 101, 'completed', '2024-02-29 13:15:00');
