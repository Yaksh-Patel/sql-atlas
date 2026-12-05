-- name: Many runs from each depot
-- checks: A driver with three Harbourside runs and two Millbrook runs is listed once; a driver with two Millbrook runs only is not listed.
INSERT INTO runs VALUES
    (21, 110, 2, '2024-10-01'),
    (22, 110, 4, '2024-10-02'),
    (23, 111, 4, '2024-10-02'),
    (24, 110, 2, '2024-10-03'),
    (25, 111, 4, '2024-10-04'),
    (26, 110, 4, '2024-10-05'),
    (27, 110, 2, '2024-10-07'),
    (28, 112, 6, '2024-10-07');
