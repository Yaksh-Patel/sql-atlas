-- name: A release that always timed out
-- checks: Every load of 5.6.0-rc timed out; it still gets a row with timed_loads 0, its timeouts, and NULL percentiles. A release with no timeouts shows 0.
INSERT INTO page_loads VALUES
    (61, 31, '5.6.0-rc', '2026-11-20 08:00:00', NULL),
    (62, 32, '5.6.0-rc', '2026-11-20 08:15:00', NULL),
    (63, 33, '5.6.0-rc', '2026-11-20 08:30:00', NULL),
    (64, 34, '5.5.2',    '2026-11-17 09:00:00', 720),
    (65, 35, '5.5.2',    '2026-11-17 09:15:00', 805),
    (66, 36, '5.5.2',    '2026-11-17 09:30:00', 690);
