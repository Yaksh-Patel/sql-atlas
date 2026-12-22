-- name: The largest depot changes
-- checks: Each week has a different largest depot, a depot closes for a whole week, and one week has no parcels at all and so no row.
INSERT INTO depot_daily_volumes VALUES
    (1, '2025-10-06', 2400),
    (2, '2025-10-06', 300),
    (3, '2025-10-06', 200),
    (4, '2025-10-06', 100),
    (1, '2025-10-15', 90),
    (2, '2025-10-15', 700),
    (3, '2025-10-15', 120),
    (4, '2025-10-15', 80),
    (3, '2025-10-21', 600),
    (4, '2025-10-22', 250),
    (2, '2025-10-23', 150),
    (1, '2025-11-05', 110),
    (2, '2025-11-05', 90),
    (3, '2025-11-05', 130),
    (4, '2025-11-05', 640);
