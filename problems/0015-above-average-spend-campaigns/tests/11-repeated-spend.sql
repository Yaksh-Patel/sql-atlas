-- name: Many campaigns with the same spend
-- checks: The average is over campaigns, so four campaigns of 100.00 each count four times: the average is 186.67 and both 220.00 and 500.00 are above it.
INSERT INTO campaigns VALUES
    (1, 'Seed swap newsletter', 'email',  '2025-01-13', 100.00),
    (2, 'Spring bulbs',         'email',  '2025-02-17', 100.00),
    (3, 'Herb kit launch',      'email',  '2025-03-21', 100.00),
    (4, 'Summer sale',          'email',  '2025-04-07', 100.00),
    (5, 'Autumn bulbs',         'search', '2025-08-08', 220.00),
    (6, 'Holiday wreaths',      'social', '2025-11-24', 500.00);
