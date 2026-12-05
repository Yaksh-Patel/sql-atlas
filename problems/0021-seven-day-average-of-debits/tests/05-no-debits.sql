-- name: No debits at all
-- checks: With only credits, every one of the 31 days is still returned, with a total and an average of 0.
INSERT INTO transactions VALUES
    (70401, 5001, 'credit', 2450.00, '2025-02-27 09:00:00', 'Salary'),
    (70402, NULL, 'credit',  300.00, '2025-03-04 11:05:00', 'Unrecognised reference'),
    (70403, 5002, 'credit',  120.00, '2025-03-18 15:30:00', 'Refund'),
    (70404, 5003, 'credit', 1800.00, '2025-03-31 09:00:00', 'Salary');
