-- name: Midnight at either end of March
-- checks: 00:00:00 on 1 March is in March; 00:00:00 on 1 April and 23:59:59 on 28 February are not.
INSERT INTO accounts VALUES
    (5001, 1, 'current'),
    (5002, 2, 'savings'),
    (5003, 3, 'current'),
    (5004, 4, 'credit_card');

INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 1000.00, '2025-04-01 00:00:00', 'Interest'),
    (70002, 5002, 'credit',    3.12, '2025-03-01 00:00:00', 'Interest'),
    (70003, 5003, 'debit',    45.00, '2025-02-28 23:59:59', 'Taxi'),
    (70004, 5004, 'debit',   210.00, '2025-03-15 14:30:00', 'Electronics');
