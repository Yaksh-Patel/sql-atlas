-- name: Month ends
-- checks: Loans issued on the 29th, 30th and 31st, and on 29 February 2024: each due date counts from the issue date, so the day comes back after a short month.
INSERT INTO loans VALUES
    (351, 1200.00, 0.00, 200.00, '2025-01-31'),
    (352,  900.00, 4.50, 300.00, '2024-02-29'),
    (353, 1000.00, 7.20, 260.00, '2025-08-31'),
    (354,  700.00, 0.00, 100.00, '2024-11-30'),
    (355,  450.00, 6.60, 160.00, '2023-12-29');
