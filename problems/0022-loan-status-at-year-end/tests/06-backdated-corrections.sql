-- name: Backdated corrections
-- checks: The latest change is decided by changed_at, not change_id: a correction recorded later can take effect earlier.
INSERT INTO loan_status_changes VALUES
    (90501, 351, 'active',     '2023-01-16 10:00:00'),
    (90502, 351, 'repaid',     '2024-10-31 12:00:00'),
    (90509, 351, 'in_arrears', '2024-06-03 02:00:00'),
    (90503, 352, 'active',     '2024-02-20 09:30:00'),
    (90504, 352, 'in_arrears', '2024-09-02 02:00:00'),
    (90510, 352, 'active',     '2024-08-30 10:00:00'),
    (90505, 353, 'active',     '2023-12-01 13:00:00'),
    (90506, 353, 'in_arrears', '2024-05-02 02:00:00'),
    (90507, 353, 'active',     '2024-05-20 09:15:00');
