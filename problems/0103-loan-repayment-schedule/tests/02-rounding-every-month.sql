-- name: Rounding every month
-- checks: Longer loans at awkward rates, where rounding the interest to the penny each month (halves up) gives a different path from rounding only at the end.
INSERT INTO loans VALUES
    (311,  9000.00,  8.10, 400.00, '2024-06-03'),
    (312, 15000.00, 19.98, 750.00, '2023-09-12'),
    (313,  4321.00,  7.29, 333.33, '2025-01-20'),
    (314,  6250.00,  5.67, 512.50, '2024-02-14');
