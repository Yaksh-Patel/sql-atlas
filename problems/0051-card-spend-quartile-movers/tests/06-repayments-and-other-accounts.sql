-- name: Repayments, refunds and other accounts
-- checks: Only debits on credit-card accounts are spend: card repayments and refunds, current and savings accounts, and unmatched payments are all ignored.
INSERT INTO accounts VALUES
    (5061, 61, 'credit_card'),
    (5062, 61, 'current'),
    (5063, 62, 'credit_card'),
    (5064, 62, 'savings'),
    (5065, 63, 'credit_card'),
    (5066, 64, 'credit_card'),
    (5067, 65, 'credit_card'),
    (5068, 66, 'current');

INSERT INTO transactions VALUES
    (75001, 5061, 'debit',   780.00, '2025-01-24 12:30:00', 'Furniture'),
    (75002, 5062, 'debit',  2900.00, '2025-02-01 08:00:00', 'Rent'),
    (75003, 5063, 'debit',  1120.00, '2025-02-15 14:10:00', 'Laptop'),
    (75004, 5063, 'credit', 1120.00, '2025-03-01 09:00:00', 'Refund'),
    (75005, 5065, 'debit',   640.00, '2025-03-19 18:45:00', 'Clothes'),
    (75006, 5066, 'debit',   410.00, '2025-04-07 11:25:00', 'Groceries'),
    (75007, 5067, 'debit',   225.00, '2025-05-16 20:05:00', 'Restaurant'),
    (75008, NULL, 'credit', 5000.00, '2025-05-30 10:00:00', 'Returned payment'),
    (75009, 5064, 'debit',  3000.00, '2025-06-10 09:30:00', 'Transfer out'),
    (75010, 5061, 'debit',   190.00, '2025-07-11 13:15:00', 'Books'),
    (75011, 5061, 'credit',  970.00, '2025-07-28 09:00:00', 'Card repayment'),
    (75012, 5063, 'debit',   880.00, '2025-08-21 16:50:00', 'Flights'),
    (75013, 5065, 'debit',   720.00, '2025-09-09 12:00:00', 'Phone'),
    (75014, 5066, 'debit',   905.00, '2025-10-17 15:40:00', 'Bicycle'),
    (75015, 5067, 'debit',  1340.00, '2025-11-03 10:35:00', 'Holiday booking'),
    (75016, 5067, 'credit', 1340.00, '2025-11-20 11:00:00', 'Refund'),
    (75017, 5068, 'debit',  4100.00, '2025-12-01 08:00:00', 'Rent'),
    (75018, 5062, 'debit',  2900.00, '2025-12-01 08:00:00', 'Rent');
