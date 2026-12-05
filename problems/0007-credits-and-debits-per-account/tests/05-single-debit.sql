-- name: A single debit
-- checks: One debit on one account gives credits 0, debits 12.00 and a net of -12.00.
INSERT INTO transactions VALUES
    (70001, 5001, 'debit', 12.00, '2025-08-14 07:45:00', 'Coffee and pastry');
