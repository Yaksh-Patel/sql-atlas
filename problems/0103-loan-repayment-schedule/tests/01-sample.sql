-- name: Sample
-- checks: The visible example: an interest-free loan paid off in equal instalments, loans whose last payment is smaller, and a loan issued on the 31st.
INSERT INTO loans VALUES
    (301,  600.00,  0.00, 100.00, '2025-01-15'),
    (302, 2500.00,  6.90, 220.00, '2024-01-31'),
    (303,  900.00, 12.00, 400.00, '2025-03-10'),
    (304, 1800.00,  4.80, 450.00, '2024-11-30');
