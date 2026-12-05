-- name: Same-second ties
-- checks: Two changes at exactly the same changed_at: the higher change_id wins, and each loan still appears once.
INSERT INTO loan_status_changes VALUES
    (90101, 311, 'active',     '2024-01-05 10:00:00'),
    (90102, 311, 'in_arrears', '2024-10-01 02:00:00'),
    (90103, 311, 'active',     '2024-10-01 02:00:00'),
    (90104, 312, 'active',     '2023-06-19 13:20:00'),
    (90105, 312, 'in_arrears', '2024-05-01 02:00:00'),
    (90106, 312, 'defaulted',  '2024-05-01 02:00:00'),
    (90107, 313, 'active',     '2024-02-01 09:00:00'),
    (90108, 313, 'in_arrears', '2024-02-01 09:00:00'),
    (90109, 313, 'active',     '2024-04-11 11:30:00'),
    (90111, 314, 'active',     '2024-07-07 07:07:00'),
    (90110, 314, 'repaid',     '2024-07-07 07:07:00');
