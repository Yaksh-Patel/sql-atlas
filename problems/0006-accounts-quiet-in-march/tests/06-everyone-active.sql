-- name: Every account active
-- checks: When every account has a March transaction the answer is empty, even if the only one is in the last second of 31 March.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'savings'),
    (5003, 3, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   22.50, '2025-03-02 08:10:00', 'Coffee'),
    (70002, 5002, 'credit',   4.80, '2025-03-31 23:59:59', 'Interest'),
    (70003, 5003, 'debit',  175.00, '2025-03-18 13:25:00', 'Furniture'),
    (70004, 5003, 'credit', 175.00, '2025-04-05 09:00:00', 'Card repayment');
