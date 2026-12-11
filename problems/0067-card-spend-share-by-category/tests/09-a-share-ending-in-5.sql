-- name: A share that ends in 5
-- checks: 98.00 of 800.00 is exactly 12.25%, which rounds to 12.3; rounding through a float gives 12.2.
INSERT INTO transactions VALUES
    (70801, 5081, 'debit',  98.00, '2025-10-06 12:10:00', 'groceries', 'Harlow Fresh Market'),
    (70802, 5082, 'debit', 702.00, '2025-10-09 09:00:00', 'travel',    'Bluewing Air');
