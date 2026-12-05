-- name: No clicks recorded yet
-- checks: With an empty clicks table every campaign still appears, each with 0 (not 1, and not NULL).
INSERT INTO campaigns VALUES
    (1, 'Winter citrus trees', 'social', '2026-01-05'),
    (2, 'Frost cloth reminder', 'email', '2026-01-06');
