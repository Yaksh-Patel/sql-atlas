-- name: Ties across years
-- checks: A top score tied between a late quarter of one year and an early quarter of the next goes to the earlier year (Q3 2024 before Q1 2025, Q4 2023 before Q2 2024).
INSERT INTO review_scores VALUES
    (31, 2024, 2,    3,    4,    4),
    (31, 2025, 4,    4,    3,    2),
    (32, 2023, 1,    2,    3,    5),
    (32, 2024, 3,    5,    5,    4),
    (32, 2025, 5,    5,    5,    5),
    (33, 2024, NULL, NULL, NULL, 4),
    (33, 2025, 4,    NULL, NULL, NULL),
    (34, 2023, 3,    3,    4,    NULL),
    (34, 2025, 4,    2,    NULL, NULL),
    (35, 2024, 2,    5,    3,    3),
    (35, 2025, 1,    2,    2,    1);
