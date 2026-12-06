-- name: Opening balance matters
-- checks: A large opening balance keeps an account out of overdraft and a small one doesn't; rows are inserted in descending account order.
INSERT INTO accounts VALUES
    (5033, 2000.00),
    (5032, 300.00),
    (5031, 10.00),
    (5030, 1250.00);

INSERT INTO transactions VALUES
    (70309, 5033, 'debit',  1500.00, '2024-11-03 09:00:00', 'Car purchase deposit'),
    (70308, 5033, 'debit',   400.00, '2024-11-04 09:00:00', 'Transfer out'),
    (70307, 5032, 'credit',  250.00, '2024-11-01 09:00:00', 'Salary'),
    (70306, 5032, 'debit',   600.00, '2024-11-02 13:00:00', 'Rent'),
    (70305, 5031, 'debit',    25.00, '2024-11-05 19:20:00', 'Restaurant'),
    (70304, 5031, 'credit',   40.00, '2024-11-06 09:00:00', 'Transfer in'),
    (70303, 5031, 'debit',    30.00, '2024-11-09 11:10:00', 'Groceries'),
    (70302, 5030, 'debit',  1200.00, '2024-11-01 08:00:00', 'Rent'),
    (70301, 5030, 'debit',    75.25, '2024-11-02 18:00:00', 'Groceries');
