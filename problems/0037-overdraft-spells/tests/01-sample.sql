-- name: Sample
-- checks: The example from the statement: two spells in one account, a late posting with a later id, two transactions posted at the same moment, a balance that lands on exactly 0.00, an unmatched payment and an account with no transactions.
INSERT INTO accounts VALUES
    (5001, 250.00),
    (5002, 1500.00),
    (5003, 60.00),
    (5004, 0.00),
    (5005, 75.00);

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   180.00, '2025-03-01 09:00:00', 'Card payment'),
    (70002, 5002, 'debit',   400.00, '2025-03-01 14:20:00', 'Transfer out'),
    (70003, 5004, 'credit',  900.00, '2025-03-02 08:00:00', 'Salary'),
    (70004, 5001, 'debit',    95.50, '2025-03-03 12:30:00', 'Groceries'),
    (70005, 5003, 'debit',    45.00, '2025-03-04 07:00:00', 'Fuel'),
    (70006, NULL, 'credit',  300.00, '2025-03-05 11:00:00', 'Unrecognised reference'),
    (70007, 5001, 'credit', 1200.00, '2025-03-05 08:00:00', 'Salary'),
    (70008, 5002, 'debit',   230.75, '2025-03-06 11:00:00', 'Online purchase'),
    (70009, 5003, 'credit',   20.00, '2025-03-07 18:45:00', 'Transfer in'),
    (70010, 5001, 'debit',  1250.00, '2025-03-10 18:00:00', 'Rent'),
    (70011, 5003, 'debit',   100.00, '2025-03-10 09:00:00', 'Card payment'),
    (70012, 5002, 'credit',  500.00, '2025-03-11 09:00:00', 'Refund'),
    (70013, 5003, 'credit',  200.00, '2025-03-10 09:00:00', 'Transfer in'),
    (70014, 5001, 'debit',    20.00, '2025-03-12 10:00:00', 'Overdraft fee'),
    (70015, 5004, 'debit',   900.00, '2025-03-13 08:00:00', 'Transfer out'),
    (70016, 5001, 'credit',  300.00, '2025-03-14 09:00:00', 'Transfer in'),
    (70017, 5001, 'credit',   15.00, '2025-03-09 16:00:00', 'Refund');
