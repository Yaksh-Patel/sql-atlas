-- name: Paid off exactly
-- checks: Loans whose last payment equals the instalment (interest-free in equal parts, or balance plus interest exactly one instalment) end there, with no extra line for a zero balance.
INSERT INTO loans VALUES
    (341, 1000.00,  0.00, 250.00, '2025-05-19'),
    (342,  100.00, 12.00, 101.00, '2024-03-08'),
    (343, 1500.00,  0.00, 400.00, '2023-11-27');
