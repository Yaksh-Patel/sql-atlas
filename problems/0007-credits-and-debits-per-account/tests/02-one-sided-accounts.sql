-- name: Accounts with only credits or only debits
-- checks: A missing direction shows 0, not NULL, in its total and the net is still computed.
INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 500.00, '2025-05-01 10:00:00', 'Transfer in'),
    (70002, 5001, 'credit',   2.15, '2025-05-31 23:00:00', 'Interest'),
    (70003, 5002, 'debit',   45.00, '2025-05-03 08:20:00', 'Taxi'),
    (70004, 5002, 'debit',   12.99, '2025-05-11 19:00:00', 'Subscription'),
    (70005, 5003, 'credit', 1250.00, '2025-05-25 09:00:00', 'Salary'),
    (70006, 5003, 'debit',  1250.00, '2025-05-26 09:00:00', 'Transfer out');
