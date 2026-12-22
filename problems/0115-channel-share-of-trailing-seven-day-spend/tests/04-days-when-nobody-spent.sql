-- name: Days when nobody spent
-- checks: No campaign spends on 2, 3, 5, 6 and 8 June, but each of those days still has a row per channel with its look-back total.
INSERT INTO campaigns VALUES
    (31, 'Shade plants', 'search'),
    (32, 'Cactus corner', 'video');

INSERT INTO daily_spend VALUES
    (31, '2025-05-31', 100.00),
    (32, '2025-06-01', 50.00),
    (31, '2025-06-04', 40.00),
    (32, '2025-06-04', 85.00),
    (31, '2025-06-07', 66.00),
    (32, '2025-06-09', 24.00),
    (31, '2025-06-10', 30.00);
