-- name: Exactly 30 and 31 days
-- checks: At the same time of day, gaps of exactly 30 days are in (including two in a row across February) and 29 is in, while 31 days is out.
INSERT INTO appointments VALUES
    (6101, 1201, 120, 'completed', '2025-04-01 10:00:00'),
    (6102, 1201, 120, 'completed', '2025-05-01 10:00:00'),
    (6103, 1202, 121, 'completed', '2025-04-01 11:15:00'),
    (6104, 1202, 121, 'completed', '2025-05-02 11:15:00'),
    (6105, 1203, 122, 'completed', '2025-01-05 14:30:00'),
    (6106, 1203, 122, 'completed', '2025-02-04 14:30:00'),
    (6107, 1203, 122, 'completed', '2025-03-06 14:30:00'),
    (6108, 1204, 120, 'completed', '2025-04-10 09:45:00'),
    (6109, 1204, 120, 'completed', '2025-05-09 09:45:00'),
    (6110, 1205, 121, 'completed', '2025-04-10 16:00:00'),
    (6111, 1205, 121, 'completed', '2025-04-24 16:00:00'),
    (6112, 1205, 121, 'completed', '2025-05-25 16:00:00');
