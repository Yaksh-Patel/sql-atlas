-- name: Single-transaction accounts
-- checks: Accounts with one transaction each: one is overdrawn by a penny, one lands on exactly 0.00, one only receives money.
INSERT INTO accounts VALUES
    (5070, 20.00),
    (5071, 20.00),
    (5072, 0.00);

INSERT INTO transactions VALUES
    (70701, 5070, 'debit',  20.01, '2025-02-28 23:59:59', 'Card payment'),
    (70702, 5071, 'debit',  20.00, '2025-03-01 00:00:00', 'Card payment'),
    (70703, 5072, 'credit',  5.00, '2025-03-01 00:00:00', 'Transfer in');
