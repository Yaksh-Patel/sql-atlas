-- name: Equal spend
-- checks: Three categories spend exactly the same and are ordered by name; rows are inserted in a different order from the answer, and a late-evening 31 October purchase decides the top spot.
INSERT INTO transactions VALUES
    (70501, 5051, 'debit',  40.00, '2025-10-30 12:00:00', 'travel',        'Coastline Rail'),
    (70502, 5052, 'debit',  25.00, '2025-10-02 13:00:00', 'health',        'Greenleaf Pharmacy'),
    (70503, 5053, 'debit',  25.00, '2025-10-03 14:00:00', 'entertainment', 'Moorgate Cinema'),
    (70504, 5051, 'debit',  25.00, '2025-10-05 15:00:00', 'dining',        'Saffron Yard'),
    (70505, 5052, 'debit',  30.00, '2025-10-31 21:30:00', 'travel',        'Bluewing Air'),
    (70506, 5053, 'debit',  55.00, '2025-10-20 10:00:00', 'groceries',     'Harlow Fresh Market');
