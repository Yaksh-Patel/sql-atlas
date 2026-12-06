-- name: Zero and repeated spells
-- checks: A balance of exactly 0.00 is not overdrawn: going from 0.00 to below zero starts a spell, and coming back to 0.00 ends one. Three spells span five negative balances.
INSERT INTO accounts VALUES
    (5040, 100.00),
    (5041, 20.00);

INSERT INTO transactions VALUES
    (70401, 5040, 'debit',  100.00, '2025-04-01 09:00:00', 'Transfer out'),
    (70402, 5040, 'debit',   30.00, '2025-04-02 09:00:00', 'Card payment'),
    (70403, 5040, 'credit',  30.00, '2025-04-03 09:00:00', 'Refund'),
    (70404, 5040, 'debit',    1.00, '2025-04-04 09:00:00', 'Account fee'),
    (70405, 5040, 'debit',   49.00, '2025-04-05 09:00:00', 'Card payment'),
    (70406, 5040, 'debit',   25.00, '2025-04-06 09:00:00', 'Card payment'),
    (70407, 5040, 'credit',  75.00, '2025-04-07 09:00:00', 'Transfer in'),
    (70408, 5040, 'credit',  10.00, '2025-04-08 09:00:00', 'Refund'),
    (70409, 5040, 'debit',   20.00, '2025-04-09 09:00:00', 'Card payment'),
    (70410, 5040, 'credit', 500.00, '2025-04-10 09:00:00', 'Salary'),
    (70411, 5041, 'debit',   20.00, '2025-04-03 12:00:00', 'Card payment'),
    (70412, 5041, 'credit',   5.00, '2025-04-04 12:00:00', 'Refund'),
    (70413, 5041, 'debit',    5.00, '2025-04-05 12:00:00', 'Card payment');
