-- name: Refunds and other payments
-- checks: Card refunds and payments without a merchant category are not spend: they neither add to a month, nor reduce it, nor give a month a row of its own.
INSERT INTO transactions VALUES
    (70401, 5041, 'debit',  200.00, '2024-07-06 12:00:00', 'travel',        'Coastline Rail'),
    (70402, 5041, 'credit', 150.00, '2024-07-20 09:00:00', 'travel',        'Refund, Coastline Rail'),
    (70403, 5042, 'debit',  900.00, '2024-07-01 08:00:00', NULL,            'Transfer out'),
    (70404, 5042, 'debit',  100.00, '2024-08-14 18:20:00', 'dining',        'Saffron Yard'),
    (70405, 5043, 'credit',  45.00, '2024-10-03 15:00:00', 'online_retail', 'Refund, Parcelbird'),
    (70406, 5043, 'debit',  260.00, '2025-07-09 10:10:00', 'travel',        'Bluewing Air'),
    (70407, 5041, 'credit', 260.00, '2025-07-28 10:10:00', 'travel',        'Refund, Bluewing Air'),
    (70408, 5042, 'debit',  320.00, '2025-08-01 09:00:00', NULL,            'Council tax'),
    (70409, 5043, 'credit',  30.00, '2025-08-19 13:00:00', 'dining',        'Refund, Saffron Yard'),
    (70410, 5041, 'debit',   40.00, '2025-10-21 19:00:00', 'online_retail', 'Parcelbird'),
    (70411, NULL, 'credit', 500.00, '2025-10-02 11:00:00', NULL,            'Unmatched reference QB-90417'),
    (70412, 5042, 'credit', 1800.00, '2025-10-24 06:00:00', NULL,           'Salary, Ostwick Engineering');
