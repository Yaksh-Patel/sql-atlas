-- name: Three changes at once
-- checks: A batch run records three changes for one loan at the same second; only the highest change_id is kept.
INSERT INTO loan_status_changes VALUES
    (90601, 361, 'active',     '2023-09-09 09:00:00'),
    (90604, 361, 'active',     '2024-11-01 02:00:00'),
    (90603, 361, 'defaulted',  '2024-11-01 02:00:00'),
    (90602, 361, 'in_arrears', '2024-11-01 02:00:00'),
    (90605, 362, 'active',     '2024-04-04 12:00:00'),
    (90606, 362, 'in_arrears', '2024-11-01 02:00:00');
