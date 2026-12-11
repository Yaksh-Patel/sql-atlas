-- name: A penny above the average
-- checks: The comparison is with the exact average: 1000.01 is above an average of 1000.005, although that average rounds to 1000.01.
INSERT INTO campaigns VALUES
    (1, 'Seed tray bundle', 'email',  '2025-03-03', 1000.00),
    (2, 'Compost week',     'search', '2025-03-17', 1000.01);
