-- name: Return trunks with different hours
-- checks: Almost every link has a return trunk with its own hours, and several lead back into Northgate: Northgate is never a destination, and a return trunk's hours never apply to the outbound direction.
INSERT INTO trunk_links VALUES
    (1, 2, 3.0),
    (2, 1, 1.0),
    (1, 3, 2.5),
    (3, 1, 2.0),
    (2, 3, 4.0),
    (3, 2, 0.5),
    (3, 4, 5.0),
    (4, 3, 1.5),
    (2, 4, 6.5),
    (4, 2, 2.0),
    (4, 5, 2.0),
    (5, 4, 2.0),
    (5, 1, 3.5);
