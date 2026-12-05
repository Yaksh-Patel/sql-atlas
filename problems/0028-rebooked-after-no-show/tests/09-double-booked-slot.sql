-- name: Two follow-ups in the same slot
-- checks: When two follow-ups share the earliest slot (a double booking), the one with the lower appointment_id is the first, and only one row is returned.
INSERT INTO appointments VALUES
    (5000, 1801, 100, 'no_show',   '2024-10-07 11:00:00'),
    (5002, 1801, 100, 'completed', '2024-10-10 11:00:00'),
    (5001, 1801, 100, 'completed', '2024-10-10 11:00:00'),
    (5003, 1802, 102, 'no_show',   '2024-10-08 14:45:00'),
    (5004, 1802, 102, 'completed', '2024-10-21 10:00:00');
