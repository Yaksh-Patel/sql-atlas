-- name: Breaks of 179, 180 and 181 days
-- checks: Breaks of exactly 180 days are returns whether the earlier visit was in the morning or the evening; 179 days is regular, 181 a return.
INSERT INTO appointments VALUES
    (6028, 1101, 102, 'completed', '2024-08-15 18:30:00'),
    (6010, 1101, 102, 'completed', '2025-02-11 07:15:00'),
    (6019, 1102, 103, 'completed', '2024-08-15 07:15:00'),
    (6037, 1102, 103, 'completed', '2025-02-11 18:30:00'),
    (6031, 1103, 104, 'completed', '2024-08-16 07:15:00'),
    (6022, 1103, 104, 'completed', '2025-02-11 18:30:00'),
    (6025, 1104, 105, 'completed', '2024-08-14 18:30:00'),
    (6013, 1104, 105, 'completed', '2025-02-11 07:15:00'),
    (6007, 1105, 106, 'completed', '2024-08-16 18:30:00'),
    (6016, 1105, 106, 'completed', '2025-02-11 07:15:00'),
    (6034, 1106, 100, 'completed', '2024-09-10 12:00:00'),
    (6004, 1106, 100, 'completed', '2025-03-09 12:00:00'),
    (6001, 1107, 101, 'completed', '2024-09-10 12:00:00'),
    (6040, 1107, 101, 'completed', '2025-03-08 12:00:00');
