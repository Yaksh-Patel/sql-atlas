-- name: Same-moment batch
-- checks: Several transactions share one posted_at. They still apply one at a time in txn_id order, so a debit ahead of a credit in the batch can overdraw the account for a moment.
INSERT INTO accounts VALUES
    (5010, 100.00),
    (5011, 100.00),
    (5012, 50.00);

INSERT INTO transactions VALUES
    (70103, 5010, 'credit', 500.00, '2025-06-02 00:00:00', 'Transfer in'),
    (70102, 5010, 'credit',  40.00, '2025-06-02 00:00:00', 'Refund'),
    (70101, 5010, 'debit',  150.00, '2025-06-02 00:00:00', 'Direct debit'),
    (70105, 5011, 'debit',  250.00, '2025-06-02 00:00:00', 'Direct debit'),
    (70104, 5011, 'credit', 200.00, '2025-06-02 00:00:00', 'Salary'),
    (70108, 5012, 'debit',   90.00, '2025-06-03 10:00:00', 'Card payment'),
    (70107, 5012, 'credit', 100.00, '2025-06-03 10:00:00', 'Transfer in'),
    (70106, 5012, 'debit',   80.00, '2025-06-03 10:00:00', 'Card payment'),
    (70109, 5012, 'credit', 300.00, '2025-06-04 09:00:00', 'Salary');
