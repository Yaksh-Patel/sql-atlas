-- name: Around midnight on 31 December
-- checks: A change at 23:59:59 on 31 December counts; one at exactly midnight on 1 January 2025 does not.
INSERT INTO loan_status_changes VALUES
    (90401, 341, 'active',     '2024-03-03 10:00:00'),
    (90402, 341, 'repaid',     '2024-12-31 23:59:59'),
    (90403, 342, 'active',     '2024-06-06 09:00:00'),
    (90404, 342, 'in_arrears', '2025-01-01 00:00:00'),
    (90405, 343, 'active',     '2023-07-14 11:00:00'),
    (90406, 343, 'in_arrears', '2024-12-31 00:00:00'),
    (90407, 344, 'active',     '2025-01-01 00:00:00');
