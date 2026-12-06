-- name: Overdrawn by the first transaction
-- checks: An account's very first transaction takes it below zero. That starts a spell: the balance before it is the opening balance.
INSERT INTO accounts VALUES
    (5020, 40.00),
    (5021, 0.00),
    (5022, 500.00);

INSERT INTO transactions VALUES
    (70201, 5020, 'debit',  100.00, '2025-01-06 10:15:00', 'Card payment'),
    (70202, 5020, 'credit', 200.00, '2025-01-10 09:00:00', 'Transfer in'),
    (70203, 5020, 'debit',  150.00, '2025-01-20 17:30:00', 'Utility bill'),
    (70211, 5021, 'debit',    5.00, '2025-01-07 08:00:00', 'Account fee'),
    (70212, 5021, 'debit',   10.00, '2025-02-07 08:00:00', 'Account fee'),
    (70221, 5022, 'debit',  120.00, '2025-01-08 12:00:00', 'Groceries'),
    (70222, 5022, 'debit',  380.00, '2025-01-15 12:00:00', 'Rent');
