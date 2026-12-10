-- name: Ties within a year
-- checks: When two, three or four quarters of one year share the top score, the earliest quarter wins and the person still has exactly one row.
INSERT INTO review_scores VALUES
    (21, 2025, 4, 5, 5, 5),
    (22, 2024, 3, 3, 3, 3),
    (23, 2025, 2, 4, 1, 4),
    (24, 2024, 5, 3, 2, 5),
    (25, 2023, 1, 2, 3, 3),
    (25, 2024, 2, 1, 2, 1),
    (26, 2025, 3, 2, 1, 2);
