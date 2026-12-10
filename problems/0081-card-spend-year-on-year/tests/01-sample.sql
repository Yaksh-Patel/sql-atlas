-- name: Sample
-- checks: The example from the statement: card purchases in four months of 2024 and five of 2025, February 2025 with nothing a year earlier, a May with only a refund, and a rent payment, a salary and an unmatched payment with no category.
INSERT INTO transactions VALUES
    (70001, 5001, 'debit',   120.00, '2024-01-08 12:30:00', 'groceries',     'Harlow Fresh Market'),
    (70002, 5002, 'debit',    80.00, '2024-01-21 19:05:00', 'dining',        'The Copper Spoon'),
    (70003, 5003, 'debit',   150.00, '2024-03-14 10:00:00', 'fuel',          'Ridgeway Services'),
    (70004, 5001, 'debit',   400.00, '2024-04-02 08:45:00', 'travel',        'Bluewing Air'),
    (70005, 5001, 'credit',   50.00, '2024-04-20 11:00:00', 'travel',        'Refund, Bluewing Air'),
    (70006, 5004, 'debit',  1150.00, '2024-05-01 09:00:00', NULL,            'Rent, Fenwick Lettings'),
    (70007, 5002, 'debit',    90.00, '2024-06-11 17:40:00', 'online_retail', 'Parcelbird'),
    (70008, 5003, 'debit',   230.00, '2025-01-17 13:15:00', 'groceries',     'Pennyfield Grocers'),
    (70009, 5004, 'debit',    60.00, '2025-02-03 20:10:00', 'entertainment', 'Moorgate Cinema'),
    (70010, 5001, 'debit',   120.00, '2025-03-05 18:30:00', 'dining',        'Saffron Yard'),
    (70011, 5002, 'debit',    45.00, '2025-03-29 09:20:00', 'fuel',          'Northgate Fuel'),
    (70012, 5003, 'debit',   300.00, '2025-04-12 07:55:00', 'travel',        'Coastline Rail'),
    (70013, 5004, 'credit',   35.00, '2025-05-09 14:00:00', 'online_retail', 'Refund, Parcelbird'),
    (70014, 5002, 'credit', 2480.00, '2025-05-23 06:00:00', NULL,            'Salary, Ostwick Engineering'),
    (70015, NULL, 'credit',  150.00, '2025-06-18 11:12:00', NULL,            'Unmatched reference QB-88213'),
    (70016, 5001, 'debit',    99.00, '2025-06-30 21:45:00', 'health',        'Greenleaf Pharmacy');
