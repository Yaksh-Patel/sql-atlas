-- name: Across the year end
-- checks: January orders whose 30-day windows reach back into December; a touch from early December is too old, and a New Year's Day touch after an order belongs only to the next one.
INSERT INTO touches VALUES
    (900701, 1701, 'display', '2024-12-05 12:00:00'),
    (900702, 1701, 'search',  '2024-12-20 09:00:00'),
    (900703, 1701, 'social',  '2025-01-01 00:30:00'),
    (900704, 1702, 'email',   '2024-12-31 23:59:59'),
    (900705, 1702, 'video',   '2025-01-02 10:00:00');

INSERT INTO orders VALUES
    (80701, 1701, '2024-12-31 22:00:00', 28.00),
    (80702, 1701, '2025-01-08 16:00:00', 52.00),
    (80703, 1702, '2025-01-01 00:00:00', 44.00);
