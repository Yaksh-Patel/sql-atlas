-- name: Hubs with two-digit ids
-- checks: The quickest route to depot 2 runs through hub 12: a depot is on a route only if its whole id is, so 2 is not "already visited" because 12 is.
INSERT INTO trunk_links VALUES
    (1, 12, 1.0),
    (12, 2, 1.0),
    (1, 2, 5.0),
    (2, 9, 1.0),
    (1, 10, 2.0),
    (10, 11, 1.0),
    (11, 9, 3.0),
    (9, 1, 1.5);
