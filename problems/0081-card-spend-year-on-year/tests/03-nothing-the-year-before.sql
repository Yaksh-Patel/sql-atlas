-- name: Nothing the year before
-- checks: May and September 2025 had no purchases in 2024 but did in 2023: last year's spend is 0 and growth NULL, not a comparison with 2023, and the months still appear.
INSERT INTO transactions VALUES
    (70201, 5021, 'debit',  40.00, '2023-02-11 12:00:00', 'dining',    'Saffron Yard'),
    (70202, 5022, 'debit', 500.00, '2023-05-10 09:30:00', 'travel',    'Bluewing Air'),
    (70203, 5023, 'debit', 320.00, '2023-09-12 14:10:00', 'travel',    'Quayside Hotel'),
    (70204, 5021, 'debit',  75.00, '2023-11-03 18:45:00', 'groceries', 'Harlow Fresh Market'),
    (70205, 5022, 'debit',  50.00, '2024-02-19 13:20:00', 'dining',    'The Copper Spoon'),
    (70206, 5023, 'credit', 80.00, '2024-05-22 10:00:00', 'travel',    'Refund, Bluewing Air'),
    (70207, 5021, 'debit',  60.00, '2024-11-20 17:05:00', 'groceries', 'Pennyfield Grocers'),
    (70208, 5022, 'debit',  70.00, '2025-02-06 12:40:00', 'dining',    'Lantern Noodle Bar'),
    (70209, 5023, 'debit', 210.00, '2025-05-14 08:15:00', 'travel',    'Coastline Rail'),
    (70210, 5021, 'debit', 330.00, '2025-09-02 16:00:00', 'travel',    'Quayside Hotel'),
    (70211, 5022, 'debit',  90.00, '2025-11-25 19:30:00', 'groceries', 'Harlow Fresh Market');
