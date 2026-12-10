-- name: Never reviewed
-- checks: People whose rows are all NULL get no row; a person with one empty year and one reviewed year is counted only on the reviewed one.
INSERT INTO review_scores VALUES
    (41, 2025, NULL, NULL, NULL, NULL),
    (42, 2024, NULL, NULL, NULL, NULL),
    (42, 2025, NULL, NULL, NULL, NULL),
    (43, 2024, NULL, NULL, NULL, NULL),
    (43, 2025, 3,    4,    4,    NULL),
    (44, 2023, 2,    3,    2,    3),
    (44, 2024, NULL, NULL, NULL, NULL),
    (45, 2025, 4,    4,    5,    3);
