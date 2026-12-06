-- name: Ten customers
-- checks: Ten customers don't split evenly: NTILE makes quartiles of 3, 3, 2 and 2, the bigger ones first.
INSERT INTO accounts VALUES
    (5031, 31, 'credit_card'),
    (5032, 32, 'credit_card'),
    (5033, 33, 'credit_card'),
    (5034, 34, 'credit_card'),
    (5035, 35, 'credit_card'),
    (5036, 36, 'credit_card'),
    (5037, 37, 'credit_card'),
    (5038, 38, 'credit_card'),
    (5039, 39, 'credit_card'),
    (5040, 40, 'credit_card');

INSERT INTO transactions VALUES
    (72001, 5031, 'debit',  4120.00, '2025-01-12 10:00:00', 'Flights'),
    (72002, 5032, 'debit',  3875.50, '2025-01-28 13:30:00', 'Kitchen fitting'),
    (72003, 5033, 'debit',  3010.25, '2025-02-09 15:15:00', 'Laptop'),
    (72004, 5034, 'debit',  2640.00, '2025-02-25 11:45:00', 'Hotel'),
    (72005, 5035, 'debit',  1980.80, '2025-03-17 19:20:00', 'Furniture'),
    (72006, 5036, 'debit',  1455.00, '2025-04-03 09:50:00', 'Car repair'),
    (72007, 5037, 'debit',   990.10, '2025-04-29 17:05:00', 'Clothes'),
    (72008, 5038, 'debit',   720.00, '2025-05-14 12:40:00', 'Gym membership'),
    (72009, 5039, 'debit',   385.60, '2025-06-01 20:10:00', 'Restaurant'),
    (72010, 5040, 'debit',   142.35, '2025-06-21 14:25:00', 'Books'),
    (72011, 5031, 'debit',  3990.00, '2025-07-08 10:30:00', 'Holiday booking'),
    (72012, 5032, 'debit',  2210.00, '2025-07-27 16:00:00', 'Television'),
    (72013, 5033, 'debit',  3505.75, '2025-08-11 12:15:00', 'Flights'),
    (72014, 5034, 'debit',  4300.00, '2025-08-30 18:45:00', 'Wedding outfits'),
    (72015, 5035, 'debit',  1210.40, '2025-09-19 09:30:00', 'Furniture'),
    (72016, 5036, 'debit',  2995.00, '2025-10-06 14:50:00', 'Bicycle'),
    (72017, 5037, 'debit',   640.00, '2025-10-23 11:10:00', 'Groceries'),
    (72018, 5038, 'debit',   980.00, '2025-11-15 13:35:00', 'Christmas shopping'),
    (72019, 5039, 'debit',   215.90, '2025-12-04 19:55:00', 'Restaurant'),
    (72020, 5040, 'debit',   460.00, '2025-12-29 15:05:00', 'Sale purchases');
