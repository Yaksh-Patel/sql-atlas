-- name: Changes in 2025
-- checks: Changes after the year end are ignored: a loan that changed in 2025 still shows its 2024 status, and a loan issued in 2025 is left out.
INSERT INTO loan_status_changes VALUES
    (90301, 331, 'active',     '2023-02-01 09:00:00'),
    (90302, 331, 'in_arrears', '2024-11-04 02:00:00'),
    (90303, 331, 'active',     '2025-01-15 02:00:00'),
    (90304, 332, 'active',     '2024-08-08 14:00:00'),
    (90305, 332, 'repaid',     '2025-03-03 11:20:00'),
    (90306, 333, 'active',     '2025-01-20 10:00:00'),
    (90307, 333, 'in_arrears', '2025-04-01 02:00:00'),
    (90308, 334, 'active',     '2024-12-09 16:30:00');
