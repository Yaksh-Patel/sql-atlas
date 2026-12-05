-- name: More out than in
-- checks: When debits exceed credits the net flow is negative, while total_debits stays positive.
INSERT INTO transactions VALUES
    (70001, 5001, 'credit',  600.00, '2025-07-01 09:00:00', 'Transfer in'),
    (70002, 5001, 'debit',   875.40, '2025-07-02 11:15:00', 'Car repair'),
    (70003, 5001, 'debit',    99.00, '2025-07-04 17:30:00', 'Phone bill'),
    (70004, 5002, 'credit', 3100.00, '2025-07-28 09:00:00', 'Salary'),
    (70005, 5002, 'debit',  3250.25, '2025-07-29 10:00:00', 'Holiday booking');
