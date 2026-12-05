-- name: Month boundaries
-- checks: Plays at midnight on the first of a month, one second before midnight on the last day, and just outside the half-year at both ends.
INSERT INTO plays VALUES
    (50, 1, 'tv',     '2024-12-31 23:59:59'),
    (51, 2, 'web',    '2025-01-01 00:00:00'),
    (52, 3, 'mobile', '2025-01-31 23:59:59'),
    (53, 1, 'tv',     '2025-02-01 00:00:00'),
    (54, 2, 'tablet', '2025-02-28 23:59:59'),
    (55, 3, 'tv',     '2025-03-01 00:00:00'),
    (56, 4, 'web',    '2025-03-31 18:00:00'),
    (57, 1, 'mobile', '2025-04-30 23:00:00'),
    (58, 2, 'tv',     '2025-05-31 23:59:59'),
    (59, 3, 'tablet', '2025-06-01 00:00:00'),
    (60, 4, 'mobile', '2025-06-30 23:59:59'),
    (61, 1, 'tv',     '2025-07-01 00:00:00');
