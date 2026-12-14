-- name: Backfilled appointment ids
-- checks: Ids don't follow time: a patient with gaps of 19, 20 and 19 days whose ids jump back and forth qualifies, and one with a 54-day gap whose latest visit has the lowest id doesn't. Rows are loaded in no particular order.
INSERT INTO appointments VALUES
    (7702, 1601, 160, 'completed', '2025-02-14 10:00:00'),
    (7710, 1602, 161, 'completed', '2025-03-20 15:30:00'),
    (7704, 1601, 160, 'completed', '2025-03-05 10:00:00'),
    (7701, 1601, 160, 'completed', '2025-01-06 10:00:00'),
    (7712, 1602, 161, 'completed', '2025-01-25 15:30:00'),
    (7703, 1601, 160, 'completed', '2025-01-25 10:00:00'),
    (7711, 1602, 161, 'completed', '2025-01-06 15:30:00'),
    (7722, 1603, 162, 'completed', '2025-01-10 08:15:00'),
    (7721, 1603, 162, 'completed', '2025-02-01 08:15:00'),
    (7720, 1603, 162, 'completed', '2025-02-25 08:15:00');
