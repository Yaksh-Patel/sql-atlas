-- name: Sample
-- checks: The example from the statement.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 1, 'savings'),
    (5003, 2, 'current'),
    (5004, 3, 'credit_card'),
    (5005, 4, 'current'),
    (5006, 4, 'savings'),
    (5007, 5, 'credit_card'),
    (5008, 6, 'current');

INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 2450.00, '2025-02-27 09:00:00', 'Salary'),
    (70002, 5001, 'debit',    64.20, '2025-03-03 12:41:00', 'Groceries'),
    (70003, 5001, 'debit',   950.00, '2025-03-28 08:15:00', 'Rent'),
    (70004, 5002, 'credit',  200.00, '2025-02-28 18:00:00', 'Transfer in'),
    (70005, 5002, 'credit',  200.00, '2025-04-01 18:00:00', 'Transfer in'),
    (70006, 5003, 'debit',    18.75, '2025-03-14 19:22:00', 'Restaurant'),
    (70007, 5004, 'debit',   129.99, '2025-03-31 21:47:00', 'Online purchase'),
    (70008, 5005, 'credit', 1800.00, '2025-01-31 09:00:00', 'Salary'),
    (70009, 5005, 'debit',   420.00, '2025-04-02 10:30:00', 'Car insurance'),
    (70010, NULL, 'credit',  300.00, '2025-03-19 11:05:00', 'Unrecognised reference'),
    (70011, 5007, 'debit',    42.00, '2025-03-09 15:10:00', 'Fuel'),
    (70012, 5007, 'credit',   42.00, '2025-03-11 09:30:00', 'Card repayment'),
    (70013, 5003, 'credit',  760.00, '2025-03-01 07:00:00', 'Freelance invoice');
