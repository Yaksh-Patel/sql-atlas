-- name: Sample
-- checks: The example from the statement.
INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 2450.00, '2025-03-01 09:00:00', 'Salary'),
    (70002, 5001, 'debit',   950.00, '2025-03-01 09:05:00', 'Rent'),
    (70003, 5001, 'debit',    64.20, '2025-03-03 12:41:00', 'Groceries'),
    (70004, 5001, 'debit',    18.75, '2025-03-14 19:22:00', 'Restaurant'),
    (70005, 5002, 'credit',  200.00, '2025-03-02 18:00:00', 'Transfer in'),
    (70006, 5002, 'credit',    3.41, '2025-03-31 23:59:00', 'Interest'),
    (70007, 5003, 'credit',  760.00, '2025-03-05 07:00:00', 'Freelance invoice'),
    (70008, 5003, 'debit',  1120.50, '2025-03-06 15:30:00', 'Laptop'),
    (70009, 5004, 'debit',   129.99, '2025-03-08 21:47:00', 'Online purchase'),
    (70010, 5004, 'debit',    42.00, '2025-03-09 15:10:00', 'Fuel'),
    (70011, 5004, 'credit',  171.99, '2025-03-25 09:30:00', 'Card repayment'),
    (70012, NULL, 'credit',  300.00, '2025-03-19 11:05:00', 'Unrecognised reference'),
    (70013, 5005, 'credit', 1800.00, '2025-03-28 09:00:00', 'Salary'),
    (70014, 5005, 'debit',   400.00, '2025-03-28 09:10:00', 'Transfer to savings');
