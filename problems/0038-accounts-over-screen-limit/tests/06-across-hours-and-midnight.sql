-- name: Across the hour and midnight
-- checks: Concurrency is measured at a moment, not per clock hour: plays started in different hours can overlap, plays started in the same hour may not, and plays run across New Year.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (50, 'standard'), (51, 'standard'), (53, 'basic');
INSERT INTO plays VALUES
    (532, 53, 'tv',     '2025-03-08 14:30:00', 1200),
    (504, 50, 'web',    '2025-01-01 00:30:00', 1200),
    (513, 51, 'web',    '2025-03-07 21:05:00', 1200),
    (502, 50, 'mobile', '2024-12-31 23:50:00', 1800),
    (531, 53, 'tv',     '2025-03-08 14:00:00', 1200),
    (511, 51, 'tv',     '2025-03-07 20:50:00', 1800),
    (503, 50, 'tablet', '2024-12-31 23:40:00', 4200),
    (512, 51, 'mobile', '2025-03-07 20:55:00', 1800),
    (501, 50, 'tv',     '2024-12-31 23:30:00', 5400);
