-- name: Runs from other depots
-- checks: Runs from depots other than 2 and 4 neither qualify a driver nor stop one from qualifying.
INSERT INTO runs VALUES
    (41, 130, 1, '2025-03-03'),
    (42, 131, 1, '2025-03-03'),
    (43, 130, 2, '2025-03-04'),
    (44, 131, 3, '2025-03-04'),
    (45, 132, 2, '2025-03-05'),
    (46, 130, 3, '2025-03-05'),
    (47, 131, 5, '2025-03-06'),
    (48, 132, 6, '2025-03-06'),
    (49, 130, 4, '2025-03-07'),
    (50, 133, 4, '2025-03-07');
