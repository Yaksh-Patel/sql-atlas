-- name: Sample
-- checks: The example from the statement: October card purchases in five categories, a grocery refund, a rent transfer and a salary with no category, an unmatched incoming payment, and purchases in September and November.
INSERT INTO transactions VALUES
    (70001, 5003, 'debit',    64.20, '2025-10-01 08:14:00', 'groceries',     'Harlow Fresh Market'),
    (70002, 5001, 'debit',   412.00, '2025-10-02 19:40:00', 'travel',        'Bluewing Air'),
    (70003, 5007, 'debit',    28.50, '2025-10-03 13:05:00', 'dining',        'The Copper Spoon'),
    (70004, 5003, 'debit',  1150.00, '2025-10-01 09:00:00', NULL,            'Rent, Fenwick Lettings'),
    (70005, 5004, 'debit',    52.75, '2025-10-06 17:22:00', 'fuel',          'Ridgeway Services'),
    (70006, 5001, 'debit',    91.30, '2025-10-09 18:10:00', 'groceries',     'Harlow Fresh Market'),
    (70007, 5007, 'credit',   64.20, '2025-10-11 10:30:00', 'groceries',     'Refund, Harlow Fresh Market'),
    (70008, 5002, 'debit',    39.99, '2025-10-14 21:45:00', 'online_retail', 'Parcelbird'),
    (70009, 5004, 'debit',    46.10, '2025-10-17 12:55:00', 'dining',        'Saffron Yard'),
    (70010, 5002, 'credit', 2480.00, '2025-10-24 06:00:00', NULL,            'Salary, Ostwick Engineering'),
    (70011, NULL, 'credit',  150.00, '2025-10-24 11:12:00', NULL,            'Unmatched reference QB-88213'),
    (70012, 5003, 'debit',   118.45, '2025-10-25 16:20:00', 'groceries',     'Pennyfield Grocers'),
    (70013, 5001, 'debit',    25.40, '2025-10-31 20:35:00', 'dining',        'Lantern Noodle Bar'),
    (70014, 5007, 'debit',   230.00, '2025-09-29 14:00:00', 'travel',        'Coastline Rail'),
    (70015, 5004, 'debit',    61.00, '2025-11-01 09:10:00', 'fuel',          'Ridgeway Services');
