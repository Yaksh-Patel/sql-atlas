-- name: Lookback boundary
-- checks: Touches exactly 30 days (720 hours) before the order count, one a second earlier doesn't, and touches from months before are ignored.
INSERT INTO touches VALUES
    (900201, 1201, 'email',   '2025-06-01 18:00:00'),
    (900202, 1201, 'search',  '2025-06-01 17:59:59'),
    (900203, 1201, 'social',  '2025-06-20 12:00:00'),
    (900204, 1202, 'display', '2025-02-14 10:00:00'),
    (900205, 1202, 'display', '2025-03-01 10:00:00'),
    (900206, 1202, 'video',   '2025-06-25 22:00:00'),
    (900207, 1203, 'search',  '2025-04-30 09:00:00');

INSERT INTO orders VALUES
    (80201, 1201, '2025-07-01 18:00:00', 80.00),
    (80202, 1202, '2025-07-02 07:30:00', 35.00),
    (80203, 1203, '2025-07-03 15:00:00', 19.99);
