-- name: Sample
-- checks: The example from the statement: quiet days, a late-February debit inside the first windows, credits, and a debit just after March ends.
INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   950.00, '2025-02-26 08:00:00', 'Rent'),
    (70002, 5002, 'credit', 2400.00, '2025-02-28 09:00:00', 'Salary'),
    (70003, 5002, 'debit',    64.20, '2025-03-01 12:41:00', 'Groceries'),
    (70004, 5003, 'debit',    18.75, '2025-03-01 19:22:00', 'Restaurant'),
    (70005, 5001, 'debit',   120.00, '2025-03-03 10:05:00', 'Utility bill'),
    (70006, NULL, 'credit',  300.00, '2025-03-05 11:00:00', 'Unrecognised reference'),
    (70007, 5004, 'debit',    42.00, '2025-03-08 15:10:00', 'Fuel'),
    (70008, 5004, 'debit',   230.50, '2025-03-08 16:45:00', 'Online purchase'),
    (70009, 5005, 'debit',    75.00, '2025-03-12 09:30:00', 'Gym membership'),
    (70010, 5002, 'debit',  1250.00, '2025-03-15 08:00:00', 'Mortgage payment'),
    (70011, 5006, 'credit',  500.00, '2025-03-15 10:00:00', 'Transfer in'),
    (70012, 5003, 'debit',    33.40, '2025-03-19 13:10:00', 'Pharmacy'),
    (70013, 5001, 'debit',    89.99, '2025-03-22 20:15:00', 'Online purchase'),
    (70014, 5005, 'debit',    15.00, '2025-03-26 07:45:00', 'Coffee'),
    (70015, 5002, 'debit',   410.00, '2025-03-28 08:15:00', 'Car insurance'),
    (70016, 5003, 'credit', 1800.00, '2025-03-31 09:00:00', 'Salary'),
    (70017, 5006, 'debit',  2000.00, '2025-03-31 23:40:00', 'Transfer out'),
    (70018, 5001, 'debit',    55.00, '2025-04-01 00:00:00', 'Direct debit');
