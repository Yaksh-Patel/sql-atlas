-- name: Last payment with its interest
-- checks: The last payment clears what is left plus that month's interest, for leftovers from pennies to most of an instalment.
INSERT INTO loans VALUES
    (321, 1000.00, 9.90, 334.00, '2025-04-07'),
    (322, 3000.00, 6.00, 1000.00, '2024-10-01'),
    (323, 2400.00, 14.40, 610.00, '2025-06-16'),
    (324,  750.00, 3.30, 380.00, '2023-12-05');
