-- name: Half pennies at rates that don't divide evenly
-- checks: At 7.00%, 10.00% and 1.00% a year the monthly rate is a recurring decimal (0.58333...% a month), and the first month's interest is exactly half a penny over (7.035, 5.005, 4.505): it rounds up, which needs balance x rate worked out before dividing by 1200.
INSERT INTO loans VALUES
    (371, 1206.00,  7.00,  410.00, '2025-02-12'),
    (372,  600.60, 10.00,  205.00, '2024-08-31'),
    (373, 5406.00,  1.00, 1810.00, '2025-10-31');
