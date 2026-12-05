-- name: Same months, other years
-- checks: Plays from January to June of 2023 and 2024 share month numbers with the half-year but must not be counted.
INSERT INTO plays VALUES
    (30, 1, 'tv',     '2023-01-09 20:00:00'),
    (31, 2, 'web',    '2023-03-15 12:30:00'),
    (32, 3, 'mobile', '2024-01-22 07:45:00'),
    (33, 1, 'tablet', '2024-02-02 19:10:00'),
    (34, 4, 'tv',     '2024-05-30 21:00:00'),
    (35, 2, 'tv',     '2024-06-11 22:15:00'),
    (36, 3, 'mobile', '2025-01-05 08:00:00'),
    (37, 4, 'tv',     '2025-02-14 20:20:00'),
    (38, 1, 'web',    '2025-03-03 13:00:00'),
    (39, 2, 'tablet', '2025-04-19 16:40:00'),
    (40, 3, 'tv',     '2025-05-06 21:30:00'),
    (41, 4, 'mobile', '2025-06-21 23:05:00');
