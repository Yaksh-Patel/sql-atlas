-- name: Around midnight
-- checks: Days are whole UTC calendar days: one second before midnight belongs to the earlier day, midnight to the later one.
INSERT INTO transactions VALUES
    (70501, 5001, 'debit', 400.00, '2025-02-22 23:59:59', 'Late transfer'),
    (70502, 5002, 'debit', 210.00, '2025-02-23 00:00:00', 'Standing order'),
    (70503, 5003, 'debit',  49.00, '2025-03-09 23:59:59', 'Online purchase'),
    (70504, 5003, 'debit',  91.00, '2025-03-10 00:00:00', 'Online purchase'),
    (70505, 5004, 'debit', 350.00, '2025-03-31 23:59:59', 'Transfer out'),
    (70506, 5004, 'debit', 999.00, '2025-04-01 00:00:00', 'Transfer out'),
    (70507, 5005, 'debit',  63.00, '2025-03-24 00:00:00', 'Direct debit');
