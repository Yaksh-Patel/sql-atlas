-- name: Empty directory
-- checks: No employees have been loaded yet, so every timesheet has no record.
INSERT INTO timesheets VALUES
    (3701, 1, '2025-01-06', 37.5),
    (3702, 2, '2025-01-06', 37.5),
    (3703, NULL, '2025-01-06', 10.0);
