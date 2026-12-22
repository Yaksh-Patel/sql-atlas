-- name: A share ending in 5
-- checks: 98.00 of 800.00 is exactly 12.25%, which rounds to 12.3; one third shares that round to 99.9 together; and a channel with everything has 100.0.
INSERT INTO campaigns VALUES
    (81, 'Bee garden', 'email'),
    (82, 'Patio pots', 'search'),
    (83, 'Bulb club', 'social');

INSERT INTO daily_spend VALUES
    (81, '2025-05-28', 98.00),
    (82, '2025-05-30', 702.00),
    (81, '2025-06-06', 55.00),
    (82, '2025-06-06', 55.00),
    (83, '2025-06-06', 55.00);
