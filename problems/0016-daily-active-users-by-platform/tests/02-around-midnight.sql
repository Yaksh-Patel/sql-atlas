-- name: Around midnight
-- checks: 2024-06-10 00:00:00 and 2024-06-16 23:59:59 are inside the window, 2024-06-09 23:59:59 and 2024-06-17 00:00:00 are not; events either side of midnight fall on different dates.
INSERT INTO events VALUES
    (201, 1, 'web',     '2024-06-09 23:59:59'),
    (202, 2, 'web',     '2024-06-10 00:00:00'),
    (203, 3, 'ios',     '2024-06-12 23:59:59'),
    (204, 3, 'ios',     '2024-06-13 00:00:00'),
    (205, 4, 'android', '2024-06-16 23:59:59'),
    (206, 5, 'android', '2024-06-17 00:00:00'),
    (207, 1, 'web',     '2024-06-17 00:00:01');
