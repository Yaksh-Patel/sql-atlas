-- name: Big campaigns in 2026, and a tie on spend
-- checks: The average covers 2025 only: large 2026 campaigns don't raise it. Two campaigns with the same spend are ordered by campaign_id, not by name.
INSERT INTO campaigns VALUES
    (1, 'Zinnia seed week',  'email',   '2025-02-03',  3000.00),
    (2, 'Aster plug plants', 'search',  '2025-05-12',  3000.00),
    (3, 'Lawn feed guide',   'video',   '2025-06-16',  1000.00),
    (4, 'Patio pots sale',   'display', '2025-09-01',  1000.00),
    (5, 'New year launch',   'display', '2026-01-01', 60000.00),
    (6, 'Spring TV spot',    'video',   '2026-03-09', 90000.00);
