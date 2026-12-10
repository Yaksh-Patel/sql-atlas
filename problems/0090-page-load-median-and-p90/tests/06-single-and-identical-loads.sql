-- name: One load, and identical loads
-- checks: A release with a single timed load (plus a timeout) has that value as both percentiles; one where every load took 750 ms has 750.0 for both.
INSERT INTO page_loads VALUES
    (91, 61, '4.9.0', '2026-06-01 08:00:00', 1337),
    (92, 62, '4.9.0', '2026-06-01 08:10:00', NULL),
    (93, 63, '4.10.0', '2026-06-15 08:00:00', 750),
    (94, 64, '4.10.0', '2026-06-15 08:10:00', 750),
    (95, 65, '4.10.0', '2026-06-15 08:20:00', 750);
