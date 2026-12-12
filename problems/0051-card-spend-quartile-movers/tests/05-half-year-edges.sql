-- name: Edges of the halves
-- checks: The last second of 30 June is in the first half and midnight on 1 July in the second; late on 31 December 2025 counts, while purchases late on 31 December 2024 don't.
INSERT INTO accounts VALUES
    (5051, 51, 'credit_card'),
    (5052, 52, 'credit_card'),
    (5053, 53, 'credit_card'),
    (5054, 54, 'credit_card');

INSERT INTO transactions VALUES
    (74001, 5051, 'debit',   300.00, '2025-03-10 12:00:00', 'Groceries'),
    (74002, 5052, 'debit',   400.00, '2025-04-18 15:30:00', 'Clothes'),
    (74003, 5053, 'debit',   500.00, '2025-05-22 10:45:00', 'Phone'),
    (74004, 5054, 'debit',   600.00, '2025-06-05 19:10:00', 'Hotel'),
    (74005, 5051, 'debit',   900.00, '2025-06-30 23:59:59', 'Flights'),
    (74006, 5052, 'debit',  2000.00, '2024-12-31 23:59:59', 'Christmas sale'),
    (74007, 5051, 'debit',   200.00, '2025-07-01 00:00:00', 'Train tickets'),
    (74008, 5052, 'debit',   350.00, '2025-09-14 13:20:00', 'Restaurant'),
    (74009, 5053, 'debit',   450.00, '2025-10-02 11:05:00', 'Furniture'),
    (74010, 5054, 'debit',   550.00, '2025-11-27 16:40:00', 'Television'),
    (74011, 5053, 'debit',   800.00, '2025-12-31 22:15:00', 'New Year party'),
    (74012, 5054, 'debit',  1500.00, '2024-12-31 23:59:59', 'Year-end sale');
