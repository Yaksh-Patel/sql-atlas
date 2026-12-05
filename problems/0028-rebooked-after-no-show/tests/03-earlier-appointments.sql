-- name: Appointments before the no-show
-- checks: Only appointments after the missed slot count; one a week before, or earlier the same day, is not a rebooking.
INSERT INTO appointments VALUES
    (5000, 1201, 100, 'completed', '2024-05-06 09:00:00'),
    (5001, 1201, 100, 'no_show',   '2024-05-13 09:00:00'),
    (5002, 1201, 100, 'completed', '2024-05-24 09:00:00'),
    (5003, 1202, 101, 'completed', '2024-05-08 14:30:00'),
    (5004, 1202, 101, 'no_show',   '2024-05-15 14:30:00'),
    (5005, 1203, 101, 'completed', '2024-05-15 11:00:00'),
    (5006, 1203, 101, 'no_show',   '2024-05-15 16:00:00');
