-- name: Activity late on 31 March
-- checks: A transaction in the afternoon of 31 March is in March, so that account is not quiet.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'credit_card'),
    (5003, 3, 'savings'),
    (5004, 4, 'current');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',    88.40, '2025-03-31 16:20:00', 'Utilities'),
    (70002, 5002, 'debit',    15.99, '2025-03-31 23:59:59', 'Subscription'),
    (70003, 5003, 'credit',  500.00, '2025-02-10 09:00:00', 'Transfer in'),
    (70004, 5004, 'debit',    60.00, '2025-03-17 12:00:00', 'Gym');
