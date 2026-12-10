-- name: Sample
-- checks: The visible example: missing quarters, a person never reviewed, and top scores tied within a year and across years.
INSERT INTO review_scores VALUES
    (1, 2024, 3,    4,    4,    3),
    (1, 2025, 4,    3,    NULL, NULL),
    (2, 2024, NULL, NULL, 2,    3),
    (2, 2025, 3,    4,    5,    4),
    (3, 2025, 2,    3,    3,    2),
    (4, 2025, NULL, NULL, NULL, NULL),
    (5, 2024, 3,    NULL, 4,    4),
    (5, 2025, 5,    NULL, NULL, NULL),
    (6, 2023, 2,    2,    3,    3),
    (6, 2024, 3,    3,    3,    3),
    (6, 2025, 3,    2,    NULL, 3),
    (7, 2025, NULL, 4,    NULL, NULL),
    (8, 2024, 1,    2,    2,    1);
