-- name: Two changes on one day, ids the other way round
-- checks: The latest change is decided by changed_at, time of day included: the afternoon change wins even though the morning one has the higher change_id.
INSERT INTO loan_status_changes VALUES
    (91001, 371, 'active',     '2024-03-01 09:00:00'),
    (91003, 371, 'in_arrears', '2024-11-05 02:00:00'),
    (91002, 371, 'active',     '2024-11-05 15:00:00');
