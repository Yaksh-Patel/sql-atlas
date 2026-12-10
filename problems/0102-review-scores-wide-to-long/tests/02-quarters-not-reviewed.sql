-- name: Quarters not reviewed
-- checks: NULL quarters in every position (first, last, the middle, all but one) are skipped: never picked as the best and never counted.
INSERT INTO review_scores VALUES
    (11, 2025, NULL, 2,    3,    4),
    (12, 2025, 5,    4,    NULL, NULL),
    (13, 2024, 2,    NULL, NULL, 3),
    (13, 2025, NULL, 3,    NULL, 1),
    (14, 2023, NULL, NULL, NULL, 1),
    (14, 2024, 1,    1,    NULL, 2),
    (15, 2025, 4,    NULL, 4,    NULL),
    (16, 2024, 3,    3,    4,    2),
    (16, 2025, 2,    NULL, NULL, NULL);
