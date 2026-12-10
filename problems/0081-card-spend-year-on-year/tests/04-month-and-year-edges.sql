-- name: Month and year edges
-- checks: Purchases at 00:00:00 on the first of a month and at 23:59:59 on the last, including 31 December 2024 and 2025 and the leap day 29 February 2024, land in the right month and year.
INSERT INTO transactions VALUES
    (70301, 5031, 'debit',  25.00, '2024-01-01 00:00:00', 'dining',        'All Night Diner'),
    (70302, 5032, 'debit',  75.00, '2024-01-31 23:59:59', 'online_retail', 'Parcelbird'),
    (70303, 5033, 'debit',  40.00, '2024-02-01 00:00:00', 'fuel',          'Ridgeway Services'),
    (70304, 5031, 'debit',  60.00, '2024-02-29 18:00:00', 'groceries',     'Harlow Fresh Market'),
    (70305, 5032, 'debit', 200.00, '2024-12-31 23:59:59', 'travel',        'Bluewing Air'),
    (70306, 5033, 'debit', 130.00, '2025-01-01 00:00:00', 'dining',        'All Night Diner'),
    (70307, 5031, 'debit',  80.00, '2025-02-28 23:59:59', 'online_retail', 'Parcelbird'),
    (70308, 5032, 'debit', 150.00, '2025-12-01 00:00:00', 'groceries',     'Pennyfield Grocers'),
    (70309, 5033, 'debit',  90.00, '2025-12-31 23:59:59', 'entertainment', 'Moorgate Cinema'),
    (70310, 5031, 'debit', 500.00, '2023-12-31 23:59:59', 'travel',        'Coastline Rail');
