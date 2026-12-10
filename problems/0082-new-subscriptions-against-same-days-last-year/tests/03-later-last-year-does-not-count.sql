-- name: Later last year does not count
-- checks: Only last year up to the same day counts: the busy months after it, and every older year, are left out.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (310,  1, 'basic',    '2025-01-15 10:00:00'),
    (311,  2, 'basic',    '2025-02-03 19:30:00'),
    (312,  3, 'basic',    '2025-03-15 12:00:00'),
    (313,  4, 'standard', '2025-01-28 08:00:00'),
    (314,  5, 'standard', '2025-03-01 21:00:00'),
    (315,  6, 'premium',  '2025-02-22 17:45:00'),
    (316,  7, 'premium',  '2025-03-10 11:10:00'),
    (317,  8, 'premium',  '2025-03-14 23:00:00'),
    (320,  9, 'basic',    '2024-02-11 15:00:00'),
    (321, 10, 'standard', '2024-01-05 09:00:00'),
    (322, 11, 'standard', '2024-03-15 22:00:00'),
    (323, 12, 'premium',  '2024-03-03 13:00:00'),
    (330, 13, 'basic',    '2024-03-16 00:00:00'),
    (331, 14, 'basic',    '2024-05-20 10:00:00'),
    (332, 15, 'basic',    '2024-08-08 18:00:00'),
    (333, 16, 'standard', '2024-06-30 07:00:00'),
    (334, 17, 'standard', '2024-11-29 20:00:00'),
    (335, 18, 'premium',  '2024-12-24 16:00:00'),
    (336, 19, 'premium',  '2024-12-31 23:59:59'),
    (340, 20, 'basic',    '2023-02-01 10:00:00'),
    (341, 21, 'premium',  '2023-03-01 10:00:00'),
    (342, 22, 'standard', '2023-01-20 10:00:00');
