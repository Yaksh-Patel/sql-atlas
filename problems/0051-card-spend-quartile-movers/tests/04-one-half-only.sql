-- name: Spend in one half only
-- checks: Customers with card spend in only one half are left out before the quartiles are made, so they neither appear nor change anyone else's quartile.
INSERT INTO accounts VALUES
    (5041, 41, 'credit_card'),
    (5042, 42, 'credit_card'),
    (5043, 43, 'credit_card'),
    (5044, 44, 'credit_card'),
    (5045, 45, 'credit_card'),
    (5046, 46, 'credit_card'),
    (5047, 47, 'credit_card'),
    (5048, 48, 'credit_card'),
    (5049, 49, 'credit_card'),
    (5050, 50, 'credit_card');

INSERT INTO transactions VALUES
    (73001, 5041, 'debit',  1850.00, '2025-01-19 12:00:00', 'Flights'),
    (73002, 5042, 'debit',  1420.00, '2025-02-07 14:30:00', 'Sofa'),
    (73003, 5043, 'debit',   960.00, '2025-03-02 10:20:00', 'Phone'),
    (73004, 5044, 'debit',   530.00, '2025-03-26 16:45:00', 'Groceries'),
    (73005, 5045, 'debit',  6200.00, '2025-04-14 11:00:00', 'Home extension deposit'),
    (73006, 5046, 'debit',  5400.00, '2025-05-09 09:15:00', 'Car deposit'),
    (73007, 5047, 'debit',  7300.00, '2025-06-12 13:40:00', 'Kitchen fitting'),
    (73008, 5041, 'debit',  1640.00, '2025-07-15 18:20:00', 'Hotel'),
    (73009, 5042, 'debit',   870.00, '2025-08-03 12:10:00', 'Clothes'),
    (73010, 5043, 'debit',  1305.00, '2025-09-21 15:35:00', 'Laptop'),
    (73011, 5044, 'debit',   410.00, '2025-10-08 19:00:00', 'Restaurant'),
    (73012, 5048, 'debit',  8800.00, '2025-10-30 10:50:00', 'Roof repair'),
    (73013, 5049, 'debit',  3150.00, '2025-11-18 14:05:00', 'Flights'),
    (73014, 5050, 'debit',   120.00, '2025-12-10 17:30:00', 'Books'),
    (73015, 5047, 'credit', 7300.00, '2025-07-02 09:00:00', 'Card repayment');
