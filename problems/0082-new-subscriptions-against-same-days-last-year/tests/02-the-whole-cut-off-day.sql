-- name: The whole cut-off day
-- checks: Every subscription on the cut-off date counts, at any time of day, in both years: 23:59:59 last year counts even though this year's latest is at 06:30, and 00:00:00 the day after does not.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (240, 31, 'standard', '2025-09-09 06:30:00'),
    (231, 22, 'basic',    '2025-09-09 00:00:00'),
    (219, 40, 'premium',  '2025-09-09 05:15:00'),
    (226, 18, 'basic',    '2025-07-21 14:00:00'),
    (233, 25, 'standard', '2025-03-02 08:20:00'),
    (204, 11, 'basic',    '2024-09-09 00:00:00'),
    (208, 12, 'basic',    '2024-09-09 23:59:59'),
    (210, 13, 'standard', '2024-09-09 18:45:00'),
    (212, 14, 'premium',  '2024-09-10 00:00:00'),
    (214, 15, 'premium',  '2024-09-09 06:30:01'),
    (216, 16, 'premium',  '2024-05-05 12:00:00'),
    (201, 10, 'standard', '2024-02-17 09:00:00'),
    (218, 17, 'basic',    '2024-10-01 10:00:00');
