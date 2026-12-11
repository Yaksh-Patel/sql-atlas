-- name: Purchases at midnight
-- checks: A purchase at 00:00:00 on 1 January 2025 is in the first half, and one at 00:00:00 on 1 July is in the second half only.
INSERT INTO accounts VALUES
    (5061, 61, 'credit_card'),
    (5062, 62, 'credit_card'),
    (5063, 63, 'credit_card'),
    (5064, 64, 'credit_card');

INSERT INTO transactions VALUES
    (75001, 5061, 'debit', 900.00, '2025-01-01 00:00:00', 'New Year hotel'),
    (75002, 5061, 'debit', 100.00, '2025-03-12 13:20:00', 'Groceries'),
    (75003, 5062, 'debit', 800.00, '2025-02-08 10:05:00', 'Sofa'),
    (75004, 5063, 'debit', 600.00, '2025-04-21 16:30:00', 'Bicycle'),
    (75005, 5064, 'debit', 400.00, '2025-05-30 09:45:00', 'Train season ticket'),
    (75006, 5064, 'debit', 450.00, '2025-07-01 00:00:00', 'Concert tickets'),
    (75007, 5061, 'debit', 900.00, '2025-08-14 19:00:00', 'Flights'),
    (75008, 5062, 'debit', 700.00, '2025-09-02 11:15:00', 'Washing machine'),
    (75009, 5063, 'debit', 300.00, '2025-10-19 14:40:00', 'Restaurant');
