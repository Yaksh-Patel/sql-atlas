-- name: One depot does most
-- checks: A largest depot with 85% or 97% of the parcels is enough alone, and so is the only depot open that week.
INSERT INTO depot_daily_volumes VALUES
    (1, '2025-05-12', 60),
    (2, '2025-05-12', 850),
    (3, '2025-05-12', 90),
    (2, '2025-05-20', 640),
    (1, '2025-05-26', 10),
    (2, '2025-05-26', 970),
    (3, '2025-05-26', 20),
    (7, '2025-06-02', 55),
    (7, '2025-06-04', 70);
