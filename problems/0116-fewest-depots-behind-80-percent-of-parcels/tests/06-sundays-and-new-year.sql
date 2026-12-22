-- name: Sundays and New Year
-- checks: Parcels handled on a Sunday belong to the week that began the Monday before; the week from 30 December 2024 runs into January; and the same week number appears in two years.
INSERT INTO depot_daily_volumes VALUES
    (1, '2024-12-29', 400),
    (2, '2024-12-28', 100),
    (3, '2024-12-27', 350),
    (1, '2024-12-30', 200),
    (2, '2024-12-31', 500),
    (3, '2025-01-02', 450),
    (4, '2025-01-05', 150),
    (2, '2025-01-06', 90),
    (1, '2025-01-07', 300),
    (3, '2025-01-12', 260),
    (4, '2024-01-03', 500),
    (5, '2024-01-04', 300),
    (1, '2024-01-07', 250),
    (5, '2025-12-29', 220),
    (4, '2025-12-31', 130),
    (5, '2026-01-01', 210),
    (2, '2026-01-04', 400);
