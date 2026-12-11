-- name: Identical repeat plays
-- checks: One viewer watching a title twice for exactly the same time is two plays, and both count towards the median.
INSERT INTO titles VALUES
    (600, 'Lantern Row', 'drama');

INSERT INTO plays VALUES
    (1, 1, 600, 1200),
    (2, 1, 600, 1200),
    (3, 2, 600, 3000);
