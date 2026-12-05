-- name: Late February
-- checks: The first windows of March reach back to 23 February, and no further: a debit on 22 February is outside every window.
INSERT INTO transactions VALUES
    (70101, 5001, 'debit', 1000.00, '2025-02-22 14:00:00', 'Annual card fee'),
    (70102, 5002, 'debit',  700.00, '2025-02-23 10:30:00', 'Holiday booking'),
    (70103, 5003, 'debit',   70.00, '2025-02-28 18:20:00', 'Restaurant'),
    (70104, 5002, 'debit',   35.00, '2025-03-03 12:00:00', 'Taxi'),
    (70105, 5004, 'debit',  140.00, '2025-03-11 09:00:00', 'School trip');
