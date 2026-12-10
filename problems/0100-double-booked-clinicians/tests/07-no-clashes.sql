-- name: No clashes
-- checks: A full but well-run set of diaries, with back-to-back slots and a cancelled slot rebooked in its place, has no clashes at all: the answer is empty.
INSERT INTO appointments VALUES
    (5601, 1701, 160, 'completed', '2025-05-06 09:00:00', 30),
    (5602, 1702, 160, 'cancelled', '2025-05-06 09:30:00', 30),
    (5603, 1703, 160, 'completed', '2025-05-06 09:30:00', 30),
    (5604, 1704, 160, 'no_show',   '2025-05-06 10:00:00', 15),
    (5605, 1705, 160, 'completed', '2025-05-06 10:15:00', 45),
    (5606, 1706, 161, 'completed', '2025-05-06 09:00:00', 60),
    (5607, 1707, 161, 'completed', '2025-05-06 10:00:00', 60),
    (5608, 1708, 161, 'scheduled', '2025-05-07 08:00:00', 240);
