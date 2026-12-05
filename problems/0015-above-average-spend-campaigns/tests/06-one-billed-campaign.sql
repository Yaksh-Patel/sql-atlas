-- name: Only one 2025 campaign billed
-- checks: A lone billed campaign equals its own average, so nothing is above it; other years' campaigns don't change that.
INSERT INTO campaigns VALUES
    (1, 'Houseplant care tips', 'video',  '2024-03-04',  500.00),
    (2, 'Bird feeder bundle',   'social', '2024-10-14',  700.00),
    (3, 'Pond plants',          'search', '2025-05-19', 1800.00),
    (4, 'Holiday wreaths',      'social', '2025-12-08', NULL);
