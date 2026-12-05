-- name: Campaigns starting at the edges of the year
-- checks: Campaigns starting on 1 January and 31 December 2025 are in 2025; those on 31 December 2024 and 1 January 2026 are not.
INSERT INTO campaigns VALUES
    (1, 'Last-minute gifts',  'display', '2024-12-31', 8000.00),
    (2, 'New year, new beds', 'social',  '2025-01-01', 4000.00),
    (3, 'Tomato seedlings',   'search',  '2025-03-03', 1500.00),
    (4, 'Patio pots sale',    'display', '2025-06-15', 1000.00),
    (5, 'Holiday wreaths',    'social',  '2025-12-31', 3500.00),
    (6, 'January seed sale',  'email',   '2026-01-01', 6000.00);
