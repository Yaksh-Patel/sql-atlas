-- name: Across the new year
-- checks: Absences that start in 2024 or run into 2026 count only their 2025 days; one covers the whole of 2025; leave that only touches 2025 on 1 January or 31 December counts one day; leave wholly in 2024 or 2026 gives no row.
INSERT INTO absences VALUES
    (301, 31, 'annual',   '2024-12-23', '2025-01-02'),
    (302, 31, 'annual',   '2025-12-24', '2026-01-04'),
    (303, 32, 'parental', '2024-11-04', '2026-02-27'),
    (304, 33, 'sick',     '2024-12-30', '2025-01-01'),
    (305, 33, 'annual',   '2025-12-31', '2025-12-31'),
    (306, 33, 'annual',   '2026-01-01', '2026-01-09'),
    (307, 34, 'annual',   '2024-12-30', '2024-12-31'),
    (308, 34, 'annual',   '2026-01-01', '2026-01-02'),
    (309, 35, 'sick',     '2024-12-16', '2025-01-10'),
    (310, 35, 'annual',   '2025-01-06', '2025-01-17'),
    (311, 36, 'unpaid',   '2025-12-15', '2026-01-16'),
    (312, 36, 'sick',     '2025-12-29', '2026-01-03');
