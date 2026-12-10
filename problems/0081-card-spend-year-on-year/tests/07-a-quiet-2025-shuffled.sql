-- name: A quiet 2025, inserted shuffled
-- checks: Every month of 2024 has purchases but 2025 only three; months of 2025 without purchases get no row, and rows are inserted out of date order with ids that don't follow it.
INSERT INTO transactions VALUES
    (70617, 5061, 'debit',  95.00, '2025-11-18 12:00:00', 'groceries',     'Harlow Fresh Market'),
    (70603, 5062, 'debit',  31.00, '2024-03-09 12:00:00', 'dining',        'Saffron Yard'),
    (70611, 5063, 'debit', 111.00, '2024-11-09 12:00:00', 'groceries',     'Pennyfield Grocers'),
    (70601, 5061, 'debit',  11.00, '2024-01-09 12:00:00', 'fuel',          'Ridgeway Services'),
    (70615, 5062, 'debit',  62.00, '2025-03-27 12:00:00', 'dining',        'The Copper Spoon'),
    (70607, 5063, 'debit',  71.00, '2024-07-09 12:00:00', 'travel',        'Coastline Rail'),
    (70605, 5061, 'debit',  51.00, '2024-05-09 12:00:00', 'online_retail', 'Parcelbird'),
    (70612, 5062, 'debit', 121.00, '2024-12-09 12:00:00', 'groceries',     'Harlow Fresh Market'),
    (70602, 5063, 'debit',  21.00, '2024-02-09 12:00:00', 'dining',        'Lantern Noodle Bar'),
    (70616, 5061, 'debit',  71.00, '2025-07-04 12:00:00', 'travel',        'Bluewing Air'),
    (70609, 5062, 'debit',  91.00, '2024-09-09 12:00:00', 'health',        'Greenleaf Pharmacy'),
    (70604, 5063, 'debit',  41.00, '2024-04-09 12:00:00', 'fuel',          'Northgate Fuel'),
    (70610, 5061, 'debit', 101.00, '2024-10-09 12:00:00', 'entertainment', 'Moorgate Cinema'),
    (70606, 5062, 'debit',  61.00, '2024-06-09 12:00:00', 'groceries',     'Pennyfield Grocers'),
    (70608, 5063, 'debit',  81.00, '2024-08-09 12:00:00', 'dining',        'Saffron Yard'),
    (70618, 5062, 'debit', 700.00, '2025-05-01 09:00:00', NULL,            'Rent, Fenwick Lettings');
