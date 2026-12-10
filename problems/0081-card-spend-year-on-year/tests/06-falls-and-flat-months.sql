-- name: Falls and flat months
-- checks: Growth that is negative, exactly zero, above 100 % and close to -100 %, with several purchases a month and results that need rounding.
INSERT INTO transactions VALUES
    (70501, 5051, 'debit', 300.00, '2024-03-10 12:00:00', 'travel',        'Quayside Hotel'),
    (70502, 5052, 'debit', 100.00, '2025-03-11 12:00:00', 'travel',        'Coastline Rail'),
    (70503, 5053, 'debit',  90.00, '2024-04-04 18:00:00', 'dining',        'Saffron Yard'),
    (70504, 5051, 'debit',  70.00, '2025-04-03 18:00:00', 'dining',        'The Copper Spoon'),
    (70505, 5052, 'debit',  50.00, '2025-04-24 19:30:00', 'dining',        'Lantern Noodle Bar'),
    (70506, 5053, 'debit', 125.00, '2024-05-02 09:00:00', 'groceries',     'Harlow Fresh Market'),
    (70507, 5051, 'debit', 125.00, '2024-05-23 09:00:00', 'groceries',     'Pennyfield Grocers'),
    (70508, 5052, 'debit', 250.00, '2025-05-16 09:00:00', 'groceries',     'Harlow Fresh Market'),
    (70509, 5053, 'debit',  40.00, '2024-06-08 16:00:00', 'entertainment', 'Moorgate Cinema'),
    (70510, 5051, 'debit', 100.00, '2025-06-07 16:00:00', 'entertainment', 'Moorgate Cinema'),
    (70511, 5052, 'debit', 800.00, '2024-08-12 10:00:00', 'travel',        'Bluewing Air'),
    (70512, 5053, 'debit',   2.00, '2025-08-12 10:00:00', 'dining',        'Bean Counter Coffee');
