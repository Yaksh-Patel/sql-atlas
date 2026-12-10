-- name: One category
-- checks: Every October card purchase is fuel, so its share is 100.0; a rent transfer that month, and other categories in August, September and December, must not dilute it.
INSERT INTO transactions VALUES
    (70401, 5041, 'debit',   58.20, '2025-10-04 08:30:00', 'fuel',          'Ridgeway Services'),
    (70402, 5042, 'debit',   71.65, '2025-10-18 17:10:00', 'fuel',          'Northgate Fuel'),
    (70403, 5041, 'debit',  950.00, '2025-10-01 09:00:00', NULL,            'Rent, Fenwick Lettings'),
    (70404, 5042, 'debit',  120.00, '2025-08-14 12:00:00', 'groceries',     'Pennyfield Grocers'),
    (70405, 5041, 'debit',   88.00, '2025-09-20 19:30:00', 'dining',        'Saffron Yard'),
    (70406, 5043, 'debit',  240.00, '2025-12-02 10:00:00', 'online_retail', 'Parcelbird');
