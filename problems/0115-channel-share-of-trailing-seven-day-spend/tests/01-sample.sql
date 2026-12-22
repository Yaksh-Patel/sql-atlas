-- name: Sample
-- checks: The statement's example on 3 June, two search campaigns added together, early June days that look back into May, an email channel that goes quiet and comes back, and spend after 10 June that is outside the report.
INSERT INTO campaigns VALUES
    (1, 'Spring bulbs', 'search'),
    (2, 'Rose week', 'search'),
    (3, 'Balcony herbs', 'social'),
    (4, 'Growers letter', 'email');

INSERT INTO daily_spend VALUES
    (1, '2025-05-26', 90.00),
    (3, '2025-06-03', 60.00),
    (1, '2025-05-29', 80.00),
    (4, '2025-05-20', 40.00),
    (1, '2025-06-01', 70.00),
    (1, '2025-06-03', 60.00),
    (2, '2025-05-30', 50.00),
    (3, '2025-05-27', 100.00),
    (2, '2025-06-02', 40.00),
    (3, '2025-05-31', 90.00),
    (4, '2025-05-28', 50.00),
    (1, '2025-06-05', 75.00),
    (2, '2025-06-06', 45.00),
    (3, '2025-06-07', 110.00),
    (1, '2025-06-08', 85.00),
    (4, '2025-06-09', 35.00),
    (3, '2025-06-10', 95.00),
    (1, '2025-06-11', 90.00);
