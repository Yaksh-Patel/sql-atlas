-- name: Ties on quartile boundaries
-- checks: Customers with equal spend either side of a quartile boundary are split by customer_id (lower id in the higher quartile), in both halves.
INSERT INTO accounts VALUES
    (5028, 28, 'credit_card'),
    (5027, 27, 'credit_card'),
    (5026, 26, 'credit_card'),
    (5025, 25, 'credit_card'),
    (5024, 24, 'credit_card'),
    (5023, 23, 'credit_card'),
    (5022, 22, 'credit_card'),
    (5021, 21, 'credit_card');

INSERT INTO transactions VALUES
    (71001, 5027, 'debit',  1000.00, '2025-01-09 12:00:00', 'Furniture'),
    (71002, 5026, 'debit',   900.00, '2025-01-15 18:30:00', 'Flights'),
    (71003, 5025, 'debit',   500.00, '2025-02-02 10:15:00', 'Phone'),
    (71004, 5024, 'debit',  2000.00, '2025-02-20 14:00:00', 'Engagement ring'),
    (71005, 5023, 'debit',   250.00, '2025-03-04 19:45:00', 'Restaurant'),
    (71006, 5022, 'debit',  1500.00, '2025-03-11 11:20:00', 'Laptop'),
    (71007, 5021, 'debit',   900.00, '2025-04-06 09:40:00', 'Hotel'),
    (71008, 5028, 'debit',   300.00, '2025-04-22 16:10:00', 'Groceries'),
    (71009, 5027, 'debit',   500.00, '2025-05-13 13:05:00', 'Bicycle'),
    (71010, 5023, 'debit',   250.00, '2025-06-18 20:00:00', 'Theatre tickets'),
    (71011, 5028, 'debit',  2500.00, '2025-07-03 10:00:00', 'Car deposit'),
    (71012, 5026, 'debit',   700.00, '2025-07-21 15:30:00', 'Washing machine'),
    (71013, 5025, 'debit',  2500.00, '2025-08-08 12:45:00', 'Holiday booking'),
    (71014, 5024, 'debit',   400.00, '2025-08-30 17:00:00', 'Clothes'),
    (71015, 5023, 'debit',  1200.00, '2025-09-12 11:30:00', 'Course fees'),
    (71016, 5022, 'debit',  1000.00, '2025-10-01 14:20:00', 'Boiler repair'),
    (71017, 5021, 'debit',   600.00, '2025-10-25 18:50:00', 'Gifts'),
    (71018, 5027, 'debit',   600.00, '2025-11-14 09:10:00', 'Furniture'),
    (71019, 5026, 'debit',   500.00, '2025-12-02 16:40:00', 'Christmas shopping');
