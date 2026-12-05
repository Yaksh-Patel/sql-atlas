-- name: Busy days
-- checks: Several debits on one day add up to one daily total; the average is over seven daily totals, not over individual payments.
INSERT INTO transactions VALUES
    (70301, 5001, 'debit',  950.00, '2025-03-01 08:00:00', 'Rent'),
    (70302, 5002, 'debit',   12.50, '2025-03-01 09:10:00', 'Coffee'),
    (70303, 5003, 'debit',    8.25, '2025-03-01 13:30:00', 'Lunch'),
    (70304, 5004, 'debit',   29.25, '2025-03-01 18:05:00', 'Cinema'),
    (70305, 5001, 'debit',   60.00, '2025-03-02 10:00:00', 'Groceries'),
    (70306, 5002, 'debit',  600.00, '2025-03-14 08:00:00', 'Rent'),
    (70307, 5002, 'debit',   20.00, '2025-03-14 12:00:00', 'Lunch'),
    (70308, 5003, 'debit',   20.00, '2025-03-14 12:05:00', 'Lunch'),
    (70309, 5003, 'credit',  40.00, '2025-03-14 17:00:00', 'Split bill refund'),
    (70310, 5004, 'debit',  310.00, '2025-03-17 09:45:00', 'Car service'),
    (70311, 5005, 'debit',    4.80, '2025-03-17 16:20:00', 'Parking'),
    (70312, 5005, 'debit',   45.00, '2025-03-29 11:00:00', 'Florist'),
    (70313, 5006, 'debit',   45.00, '2025-03-29 11:40:00', 'Bakery');
