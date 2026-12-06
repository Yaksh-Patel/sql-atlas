-- name: Six quick legs beat one slow direct link
-- checks: The quickest route to depot 7 has six legs (6.0 hours) and beats the direct 9.0-hour link: no cap on legs, and hours decide before legs.
INSERT INTO trunk_links VALUES
    (1, 2, 1.0),
    (2, 3, 1.0),
    (3, 4, 1.0),
    (4, 5, 1.0),
    (5, 6, 1.0),
    (6, 7, 1.0),
    (1, 7, 9.0),
    (7, 1, 2.0),
    (7, 8, 0.5),
    (4, 2, 1.0);
