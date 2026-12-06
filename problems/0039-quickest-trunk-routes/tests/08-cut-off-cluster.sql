-- name: A cluster Northgate cannot reach
-- checks: Hubs 9 to 11 loop among themselves and send a lorry to Northgate, but nothing runs to them from Northgate's side, so they are left out.
INSERT INTO trunk_links VALUES
    (1, 2, 2.5),
    (2, 3, 1.0),
    (3, 2, 1.0),
    (9, 10, 1.0),
    (10, 11, 1.0),
    (11, 9, 1.0),
    (9, 1, 4.0),
    (11, 3, 2.0);
