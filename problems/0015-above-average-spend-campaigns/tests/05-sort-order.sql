-- name: Sort order and equal spend
-- checks: Rows come back by spend descending, and campaigns with equal spend by campaign_id; earlier years stay out.
INSERT INTO campaigns VALUES
    (21, 'Seed swap newsletter', 'email',   '2025-01-13',  500.00),
    (22, 'Spring bulbs',         'search',  '2025-02-17',  700.00),
    (26, 'Lawn feed guide',      'video',   '2025-09-22',  900.00),
    (24, 'Summer sale',          'display', '2025-07-07', 4200.00),
    (23, 'Herb kit launch',      'social',  '2025-04-21', 4200.00),
    (25, 'Garden furniture',     'search',  '2025-05-05', 6100.00),
    (20, 'Autumn bulbs',         'search',  '2024-08-08', 9000.00);
