-- name: Repeated amounts
-- checks: Identical amounts on the same account are separate transactions: each is added, and totals are sums, not counts.
INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   9.99, '2025-09-01 00:00:00', 'Subscription'),
    (70002, 5001, 'debit',   9.99, '2025-09-01 00:00:00', 'Subscription'),
    (70003, 5001, 'debit',   9.99, '2025-09-01 00:00:00', 'Subscription'),
    (70004, 5001, 'credit', 40.00, '2025-09-02 12:00:00', 'Transfer in'),
    (70005, 5002, 'credit',  1.00, '2025-09-05 10:00:00', 'Cashback'),
    (70006, 5002, 'credit',  1.00, '2025-09-12 10:00:00', 'Cashback'),
    (70007, 5002, 'debit',   2.00, '2025-09-20 10:00:00', 'Fee');
