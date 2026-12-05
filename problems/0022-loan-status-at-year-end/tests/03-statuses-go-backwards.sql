-- name: Statuses go backwards
-- checks: The latest status is not the alphabetically highest one: loans return to active after arrears or a bounced repayment.
INSERT INTO loan_status_changes VALUES
    (90201, 321, 'active',     '2023-03-15 10:00:00'),
    (90202, 321, 'in_arrears', '2023-08-02 02:00:00'),
    (90203, 321, 'active',     '2023-08-19 02:00:00'),
    (90204, 322, 'active',     '2023-05-05 12:00:00'),
    (90205, 322, 'repaid',     '2024-06-28 15:10:00'),
    (90206, 322, 'active',     '2024-07-02 02:00:00'),
    (90207, 323, 'active',     '2024-01-22 09:45:00'),
    (90208, 323, 'in_arrears', '2024-04-02 02:00:00'),
    (90209, 323, 'defaulted',  '2024-09-30 02:00:00'),
    (90210, 324, 'active',     '2023-10-10 10:10:00'),
    (90211, 324, 'in_arrears', '2024-02-02 02:00:00');
