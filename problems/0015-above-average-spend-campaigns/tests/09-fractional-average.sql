-- name: An average with pennies
-- checks: The average here is 1000.60, so only the 1001.00 campaign is above it: the comparison is with the average itself, not the average rounded or cut to a whole number.
INSERT INTO campaigns VALUES
    (1, 'Seed tray bundle', 'email',  '2025-03-03', 1000.20),
    (2, 'Compost week',     'search', '2025-03-17', 1000.60),
    (3, 'Bulb planting',    'video',  '2025-04-07', 1001.00);
