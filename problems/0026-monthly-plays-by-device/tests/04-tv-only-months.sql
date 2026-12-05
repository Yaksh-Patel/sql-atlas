-- name: Months on a single device
-- checks: Several months where every play was on a TV: the other device columns must be 0, not NULL and not the month's total.
INSERT INTO plays VALUES
    (70, 1, 'tv',     '2025-01-03 20:00:00'),
    (71, 2, 'tv',     '2025-01-18 21:15:00'),
    (72, 1, 'tv',     '2025-02-07 19:30:00'),
    (73, 3, 'tv',     '2025-03-12 22:00:00'),
    (74, 2, 'tv',     '2025-03-22 20:45:00'),
    (75, 3, 'tv',     '2025-03-29 18:10:00'),
    (76, 4, 'mobile', '2025-04-04 08:20:00'),
    (77, 1, 'tv',     '2025-04-10 21:00:00'),
    (78, 2, 'web',    '2025-05-15 12:00:00'),
    (79, 4, 'tv',     '2025-06-08 20:30:00');
