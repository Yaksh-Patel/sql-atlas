-- name: Perfect attendance and no attendance
-- checks: A provider with no no-shows gets 0.0 (not NULL), and one whose patients never came gets 100.0.
INSERT INTO appointments VALUES
    (5000, 1070, 100, 'completed', '2024-01-08 09:00:00'),
    (5001, 1071, 100, 'completed', '2024-01-08 09:15:00'),
    (5002, 1072, 100, 'completed', '2024-01-09 09:00:00'),
    (5003, 1073, 100, 'cancelled', '2024-01-09 09:15:00'),
    (5004, 1074, 101, 'no_show',   '2024-01-08 12:00:00'),
    (5005, 1075, 101, 'no_show',   '2024-01-09 12:00:00'),
    (5006, 1076, 102, 'completed', '2024-01-10 16:30:00');
