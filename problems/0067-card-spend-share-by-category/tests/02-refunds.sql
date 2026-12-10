-- name: Refunds
-- checks: Large refunds in two categories (one refunding almost all of the month's travel) must neither add to nor reduce spend; a card repayment with no category is ignored too.
INSERT INTO transactions VALUES
    (70101, 5011, 'debit',   980.00, '2025-10-03 10:00:00', 'travel',        'Bluewing Air'),
    (70102, 5011, 'credit',  900.00, '2025-10-08 09:30:00', 'travel',        'Refund, Bluewing Air'),
    (70103, 5012, 'debit',   210.00, '2025-10-04 15:15:00', 'online_retail', 'Parcelbird'),
    (70104, 5012, 'credit',  210.00, '2025-10-12 11:45:00', 'online_retail', 'Refund, Parcelbird'),
    (70105, 5013, 'debit',   140.60, '2025-10-05 18:40:00', 'groceries',     'Pennyfield Grocers'),
    (70106, 5013, 'debit',    77.25, '2025-10-19 18:05:00', 'groceries',     'Harlow Fresh Market'),
    (70107, 5014, 'debit',    33.00, '2025-10-21 20:00:00', 'entertainment', 'Moorgate Cinema'),
    (70108, 5011, 'credit',  500.00, '2025-10-28 07:00:00', NULL,            'Card repayment');
