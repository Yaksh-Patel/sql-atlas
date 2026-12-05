-- name: Nobody has run from both
-- checks: Drivers who worked only one of the two depots, however many runs or other depots they have, give an empty answer.
INSERT INTO runs VALUES
    (31, 120, 2, '2023-05-08'),
    (32, 120, 2, '2023-05-09'),
    (33, 120, 2, '2023-05-10'),
    (34, 121, 4, '2023-05-08'),
    (35, 121, 4, '2023-05-11'),
    (36, 122, 2, '2023-05-09'),
    (37, 122, 3, '2023-05-12'),
    (38, 123, 4, '2023-05-10'),
    (39, 123, 5, '2023-05-12');
