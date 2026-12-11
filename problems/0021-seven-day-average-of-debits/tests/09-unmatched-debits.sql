-- name: Unmatched debits
-- checks: A debit with no account_id is still money leaving the bank and counts in the daily total and the averages.
INSERT INTO transactions VALUES
    (70901, 5001, 'debit', 140.00, '2025-03-04 10:00:00', 'Insurance'),
    (70902, NULL, 'debit',  70.00, '2025-03-05 11:30:00', 'Unmatched card payment'),
    (70903, NULL, 'credit', 500.00, '2025-03-05 12:00:00', 'Unmatched transfer in');
