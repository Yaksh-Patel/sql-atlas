-- name: One run from each depot on the same day
-- checks: A single run from each depot is enough, even when both are on the same day.
INSERT INTO runs VALUES
    (61, 140, 2, '2024-12-23'),
    (62, 140, 4, '2024-12-23'),
    (63, 141, 2, '2024-12-23');
