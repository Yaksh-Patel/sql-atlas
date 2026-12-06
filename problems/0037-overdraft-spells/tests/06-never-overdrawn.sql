-- name: Never overdrawn
-- checks: No account ever goes below zero (one lands exactly on 0.00, one has no transactions, and unmatched payments belong to no account), so the result is empty.
INSERT INTO accounts VALUES
    (5050, 800.00),
    (5051, 0.00),
    (5052, 45.00),
    (5053, 300.00);

INSERT INTO transactions VALUES
    (70501, 5050, 'debit',  300.00, '2025-05-01 10:00:00', 'Rent'),
    (70502, NULL, 'credit', 900.00, '2025-05-01 11:00:00', 'Unrecognised reference'),
    (70503, 5051, 'credit', 1200.00, '2025-05-02 09:00:00', 'Salary'),
    (70504, 5050, 'credit', 150.00, '2025-05-03 10:00:00', 'Transfer in'),
    (70505, 5051, 'debit',  450.00, '2025-05-03 14:00:00', 'Online purchase'),
    (70506, 5052, 'debit',   45.00, '2025-05-04 08:30:00', 'Gym membership'),
    (70507, 5051, 'debit',  700.00, '2025-05-06 09:00:00', 'Transfer out'),
    (70508, NULL, 'credit',  60.00, '2025-05-07 15:00:00', 'Unrecognised reference'),
    (70509, 5050, 'debit',  650.00, '2025-05-08 10:00:00', 'Car insurance');
