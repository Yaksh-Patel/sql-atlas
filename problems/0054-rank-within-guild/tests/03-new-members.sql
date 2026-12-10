-- name: New members and members on 0 XP
-- checks: Members with no XP yet go below members on 0 XP and share the last position; NULL is not sorted first and not treated as 0.
INSERT INTO guild_members VALUES
    (3201, 6, 1720, '2025-07-03 19:25:00'),
    (3202, 6,    0, '2025-08-14 20:00:00'),
    (3203, 6, NULL, '2025-09-30 21:40:00'),
    (3204, 6,  455, '2025-07-27 18:15:00'),
    (3205, 6, NULL, '2025-09-30 22:55:00'),
    (3206, 6,    0, '2025-09-02 17:30:00'),
    (3207, 7, NULL, '2025-09-29 23:05:00'),
    (3208, 7, 3380, '2025-07-01 18:50:00'),
    (3209, 7, 2015, '2025-07-16 20:20:00'),
    (3210, 7,    0, '2025-09-21 19:45:00');
