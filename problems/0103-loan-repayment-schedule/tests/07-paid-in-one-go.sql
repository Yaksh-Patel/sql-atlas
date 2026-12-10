-- name: Paid in one go
-- checks: Loans small enough that the first month's balance plus interest is within the instalment: a single payment, smaller than the instalment, and nothing after it.
INSERT INTO loans VALUES
    (361,  250.00, 4.80,  300.00, '2025-07-01'),
    (362, 5000.00, 3.00, 5100.00, '2024-04-15'),
    (363,   80.00, 0.00,  100.00, '2023-06-30');
