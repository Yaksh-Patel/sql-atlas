-- name: Fewer than four customers
-- checks: With three customers each quartile holds at most one, so they are quartiles 1, 2 and 3 and nobody is in quartile 4.
INSERT INTO accounts VALUES
    (5071, 71, 'credit_card'),
    (5072, 72, 'credit_card'),
    (5073, 73, 'credit_card');

INSERT INTO transactions VALUES
    (76001, 5071, 'debit',  2150.00, '2025-02-12 14:00:00', 'Flights'),
    (76002, 5072, 'debit',  1340.00, '2025-03-08 11:30:00', 'Sofa'),
    (76003, 5073, 'debit',   415.50, '2025-05-27 17:20:00', 'Clothes'),
    (76004, 5071, 'debit',   380.00, '2025-08-16 12:45:00', 'Restaurant'),
    (76005, 5072, 'debit',  1975.00, '2025-09-30 10:10:00', 'Laptop'),
    (76006, 5073, 'debit',   960.25, '2025-11-21 19:35:00', 'Christmas shopping');
