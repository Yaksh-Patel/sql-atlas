-- name: Hours in tenths
-- checks: Two three-leg routes to depot 4 both take exactly 2.4 hours (0.5 + 0.6 + 1.3, in either order), so the smaller depot ids win; hours must be added exactly, not as floating point.
INSERT INTO trunk_links VALUES
    (1, 2, 0.5),
    (2, 3, 0.6),
    (3, 4, 1.3),
    (1, 6, 1.3),
    (6, 5, 0.6),
    (5, 4, 0.5);
