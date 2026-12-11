-- name: Edges of the month
-- checks: Purchases at 2025-10-01 00:00:00 and on the evening of 31 October count; ones at 23:59:59 on 30 September and at 00:00:00 on 1 November don't, and nor does a purchase in October 2024.
INSERT INTO transactions VALUES
    (70201, 5021, 'debit',  300.00, '2025-09-30 23:59:59', 'travel',    'Coastline Rail'),
    (70202, 5021, 'debit',   45.00, '2025-10-01 00:00:00', 'dining',    'All Night Diner'),
    (70203, 5022, 'debit',   60.00, '2025-10-15 12:00:00', 'groceries', 'Pennyfield Grocers'),
    (70204, 5022, 'debit',  120.00, '2025-10-31 22:15:00', 'travel',    'Bluewing Air'),
    (70205, 5023, 'debit',   15.00, '2025-10-31 23:59:59', 'dining',    'Lantern Noodle Bar'),
    (70206, 5023, 'debit',  500.00, '2025-11-01 00:00:00', 'groceries', 'Harlow Fresh Market'),
    (70207, 5021, 'debit',  800.00, '2024-10-15 12:00:00', 'fuel',      'Ridgeway Services');
