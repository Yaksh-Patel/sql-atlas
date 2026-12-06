-- name: Links that only run one way
-- checks: Depot 4 only sends lorries towards Northgate and depot 3, so it is unreachable, and its links must not be driven backwards to shorten the route to depot 3.
INSERT INTO trunk_links VALUES
    (1, 2, 4.0),
    (2, 3, 2.0),
    (3, 1, 1.0),
    (4, 1, 0.5),
    (4, 3, 1.0),
    (1, 5, 6.0),
    (5, 6, 1.5),
    (6, 5, 1.5);
