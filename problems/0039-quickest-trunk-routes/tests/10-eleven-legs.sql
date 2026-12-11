-- name: A route through every depot and hub
-- checks: The quickest route to hub 12 calls at all eleven other depots and hubs first (11 legs, 5.5 hours) and beats the direct 9.0-hour link: no cap on legs below the size of the network.
INSERT INTO trunk_links VALUES
    (1, 2, 0.5),
    (2, 3, 0.5),
    (3, 4, 0.5),
    (4, 5, 0.5),
    (5, 6, 0.5),
    (6, 7, 0.5),
    (7, 8, 0.5),
    (8, 9, 0.5),
    (9, 10, 0.5),
    (10, 11, 0.5),
    (11, 12, 0.5),
    (1, 12, 9.0),
    (12, 1, 1.0);
