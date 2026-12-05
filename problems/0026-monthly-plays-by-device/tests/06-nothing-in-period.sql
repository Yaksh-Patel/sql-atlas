-- name: No plays in the half-year
-- checks: Every play falls outside January to June 2025, so all six months are reported with zeros.
INSERT INTO plays VALUES
    (100, 1, 'tv',     '2024-11-20 20:00:00'),
    (101, 2, 'mobile', '2024-12-24 18:30:00'),
    (102, 3, 'web',    '2025-07-04 12:00:00'),
    (103, 1, 'tablet', '2025-09-30 21:00:00');
