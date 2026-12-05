-- name: A busy month on every device
-- checks: Every device has several plays in the same month, inserted out of time order, alongside a month with one play.
INSERT INTO plays VALUES
    (120, 1, 'web',    '2025-03-28 10:00:00'),
    (121, 2, 'tv',     '2025-03-02 20:00:00'),
    (122, 3, 'tablet', '2025-03-15 17:00:00'),
    (123, 4, 'mobile', '2025-03-09 08:00:00'),
    (124, 5, 'tv',     '2025-03-21 21:30:00'),
    (125, 6, 'mobile', '2025-03-11 07:50:00'),
    (126, 7, 'tv',     '2025-03-05 19:15:00'),
    (127, 1, 'web',    '2025-03-01 09:00:00'),
    (128, 2, 'tablet', '2025-03-30 16:20:00'),
    (129, 3, 'mobile', '2025-03-18 12:40:00'),
    (130, 4, 'tv',     '2025-06-12 20:10:00');
