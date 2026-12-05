-- name: Unmatched payments
-- checks: Transactions with a NULL account_id are left out; they must not form a row of their own.
INSERT INTO transactions VALUES
    (70001, NULL, 'credit', 150.00, '2025-06-02 10:00:00', 'Unrecognised reference'),
    (70002, NULL, 'credit',  75.50, '2025-06-09 16:45:00', 'Unrecognised reference'),
    (70003, 5001, 'credit', 980.00, '2025-06-10 09:00:00', 'Pension'),
    (70004, 5001, 'debit',  210.00, '2025-06-12 14:00:00', 'Council tax'),
    (70005, NULL, 'debit',   20.00, '2025-06-15 08:00:00', 'Returned payment'),
    (70006, 5002, 'debit',   33.10, '2025-06-18 18:30:00', 'Pharmacy'),
    (70007, 5002, 'credit',  50.00, '2025-06-20 12:00:00', 'Refund');
