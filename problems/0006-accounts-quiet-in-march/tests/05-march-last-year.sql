-- name: Busy in earlier Marches
-- checks: Transactions in March 2024 or March 2023 don't count as March 2025.
INSERT INTO accounts VALUES
    (5001, 1, 'savings'),
    (5002, 2, 'current'),
    (5003, 3, 'credit_card'),
    (5004, 4, 'current');

INSERT INTO transactions VALUES
    (70001, 5001, 'credit', 2500.00, '2024-03-15 09:00:00', 'Bonus'),
    (70002, 5002, 'debit',   120.00, '2023-03-08 17:40:00', 'Concert tickets'),
    (70003, 5002, 'debit',    30.00, '2024-11-02 10:00:00', 'Bookshop'),
    (70004, 5003, 'debit',    54.30, '2025-03-12 19:00:00', 'Restaurant'),
    (70005, 5004, 'credit',  900.00, '2024-03-29 08:00:00', 'Salary');
