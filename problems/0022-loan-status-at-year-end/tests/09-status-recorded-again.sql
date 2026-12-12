-- name: The same status recorded again
-- checks: status_since is the changed_at of the latest change, even when the change before it recorded the same status.
INSERT INTO loan_status_changes VALUES
    (90901, 351, 'active',     '2024-02-01 09:00:00'),
    (90902, 351, 'active',     '2024-06-01 09:00:00'),
    (90900, 352, 'active',     '2024-01-15 09:00:00'),
    (90903, 352, 'in_arrears', '2024-03-01 02:00:00'),
    (90904, 352, 'in_arrears', '2024-09-01 02:00:00'),
    (90905, 352, 'active',     '2025-01-05 10:00:00');
