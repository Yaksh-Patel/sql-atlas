-- name: Unmatched transactions in March
-- checks: Transactions with a NULL account_id during March belong to no account and must not hide the quiet ones.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'savings'),
    (5003, 3, 'current'),
    (5004, 4, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   35.00, '2025-03-05 13:00:00', 'Pharmacy'),
    (70002, NULL, 'credit', 150.00, '2025-03-06 10:00:00', 'Unrecognised reference'),
    (70003, NULL, 'credit',  75.50, '2025-03-20 16:45:00', 'Unrecognised reference'),
    (70004, 5003, 'debit',   12.00, '2025-02-14 20:00:00', 'Florist'),
    (70005, 5004, 'debit',  310.00, '2025-03-22 11:30:00', 'Flights');
