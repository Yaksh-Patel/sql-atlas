-- name: Sample
-- checks: The example from the statement: a customer with two cards, a tie on a quartile boundary, six customers (quartiles of 2, 2, 1 and 1), a customer who spent in the first half only, a card repayment and a current-account debit.
INSERT INTO accounts VALUES
    (5001, 1, 'credit_card'),
    (5002, 1, 'current'),
    (5003, 2, 'credit_card'),
    (5004, 3, 'credit_card'),
    (5005, 4, 'credit_card'),
    (5006, 4, 'credit_card'),
    (5007, 5, 'credit_card'),
    (5008, 6, 'credit_card'),
    (5009, 7, 'credit_card'),
    (5010, 8, 'current');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit',  2310.50, '2025-02-14 19:30:00', 'Flights'),
    (70002, 5003, 'debit',  1240.00, '2025-03-03 12:10:00', 'Furniture'),
    (70003, 5004, 'debit',   455.20, '2025-06-30 21:05:00', 'Groceries'),
    (70004, 5005, 'debit',   900.00, '2025-01-22 16:45:00', 'Laptop'),
    (70005, 5006, 'debit',   600.00, '2025-04-11 10:20:00', 'Hotel'),
    (70006, 5007, 'debit',  1240.00, '2025-05-08 09:00:00', 'Dental treatment'),
    (70007, 5008, 'debit',  3105.75, '2025-03-27 14:35:00', 'Car repair'),
    (70008, 5009, 'debit',  4200.00, '2025-06-02 11:00:00', 'Wedding venue deposit'),
    (70009, 5002, 'debit',  1800.00, '2025-05-01 08:00:00', 'Rent'),
    (70010, 5001, 'debit',  1020.00, '2025-08-19 18:10:00', 'Restaurant'),
    (70011, 5003, 'debit',  2480.40, '2025-11-28 20:15:00', 'Online purchase'),
    (70012, 5004, 'debit',   610.00, '2025-07-01 00:00:00', 'Groceries'),
    (70013, 5005, 'debit',  1330.00, '2025-10-04 13:30:00', 'Sofa'),
    (70014, 5007, 'debit',  3560.00, '2025-09-15 10:45:00', 'Holiday booking'),
    (70015, 5008, 'debit',   790.00, '2025-12-20 17:25:00', 'Christmas shopping'),
    (70016, 5008, 'credit', 3105.75, '2025-07-05 09:00:00', 'Card repayment'),
    (70017, 5010, 'debit',    64.20, '2025-09-03 12:41:00', 'Groceries');
