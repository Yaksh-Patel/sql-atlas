-- name: Backdated postings
-- checks: Late postings carry a later txn_id but an earlier posted_at. Posting order, not id order, decides the balance, and an account that dipped mid-month can still end in credit.
INSERT INTO accounts VALUES
    (5060, 500.00),
    (5061, 100.00);

INSERT INTO transactions VALUES
    (70601, 5060, 'debit',   450.00, '2025-08-10 09:00:00', 'Rent'),
    (70602, 5060, 'debit',   100.00, '2025-08-12 09:00:00', 'Card payment'),
    (70603, 5060, 'credit', 1000.00, '2025-08-15 09:00:00', 'Salary'),
    (70604, 5060, 'credit',  200.00, '2025-08-11 09:00:00', 'Refund'),
    (70605, 5061, 'credit',   50.00, '2025-08-01 09:00:00', 'Transfer in'),
    (70606, 5061, 'credit',  400.00, '2025-08-20 09:00:00', 'Salary'),
    (70607, 5061, 'debit',   180.00, '2025-08-05 09:00:00', 'Card payment'),
    (70608, 5061, 'debit',    25.00, '2025-08-06 23:59:59', 'Overdraft fee');
