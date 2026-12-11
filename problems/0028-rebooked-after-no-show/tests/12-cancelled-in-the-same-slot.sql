-- name: A cancelled booking in the same slot, and two follow-ups on one day
-- checks: A cancelled appointment never counts as the rebooking, even in the same slot as a valid one; on one day, the earlier time wins, not the lower id.
INSERT INTO appointments VALUES
    (7000, 1901, 100, 'no_show',   '2024-11-04 09:00:00'),
    (7001, 1901, 100, 'cancelled', '2024-11-07 10:00:00'),
    (7002, 1901, 100, 'completed', '2024-11-07 10:00:00'),
    (7010, 1902, 101, 'no_show',   '2024-11-04 09:00:00'),
    (7012, 1902, 101, 'completed', '2024-11-06 09:00:00'),
    (7011, 1902, 101, 'completed', '2024-11-06 15:00:00');
