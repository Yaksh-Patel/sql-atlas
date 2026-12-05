-- name: A quiet March for everyone
-- checks: No account has a March transaction, so every account is listed, including those active in February or April.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 1, 'savings'),
    (5003, 2, 'current'),
    (5004, 3, 'credit_card'),
    (5005, 4, 'savings');

INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 2100.00, '2025-02-28 09:00:00', 'Salary'),
    (70002, 5001, 'debit',   950.00, '2025-04-01 08:00:00', 'Rent'),
    (70003, 5003, 'debit',    33.10, '2025-02-11 18:30:00', 'Pharmacy'),
    (70004, 5004, 'debit',    79.00, '2025-04-03 20:15:00', 'Online purchase'),
    (70005, NULL, 'credit',  250.00, '2025-04-09 10:00:00', 'Unrecognised reference');
