-- name: A single review
-- checks: People with exactly one reviewed quarter, in each of the four positions, and one person reviewed every quarter of three years.
INSERT INTO review_scores VALUES
    (51, 2025, 3,    NULL, NULL, NULL),
    (52, 2025, NULL, 1,    NULL, NULL),
    (53, 2024, NULL, NULL, 5,    NULL),
    (54, 2023, NULL, NULL, NULL, 2),
    (55, 2023, 2,    3,    3,    4),
    (55, 2024, 3,    4,    4,    3),
    (55, 2025, 4,    3,    2,    3);
