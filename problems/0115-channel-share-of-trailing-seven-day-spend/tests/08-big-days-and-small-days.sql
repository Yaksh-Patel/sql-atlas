-- name: Big days and small days
-- checks: A launch day of 5,000.00 among days of 10.00 or 20.00: the share compares seven-day totals, not single days.
INSERT INTO campaigns VALUES
    (71, 'Launch film', 'video'),
    (72, 'Pot sale', 'search');

INSERT INTO daily_spend VALUES
    (72, '2025-05-26', 10.00),
    (72, '2025-05-27', 20.00),
    (72, '2025-05-28', 10.00),
    (71, '2025-05-29', 5000.00),
    (72, '2025-05-29', 400.00),
    (72, '2025-05-30', 10.00),
    (71, '2025-06-01', 20.00),
    (72, '2025-06-02', 20.00),
    (72, '2025-06-04', 10.00),
    (71, '2025-06-05', 10.00),
    (72, '2025-06-06', 20.00),
    (71, '2025-06-08', 900.00),
    (72, '2025-06-08', 300.00),
    (72, '2025-06-09', 10.00);
