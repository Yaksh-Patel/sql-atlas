-- name: Small guilds
-- checks: A guild of one is position 1, a guild whose members all have no XP yet has everyone at position 1, and a two-member tie is 1 and 1.
INSERT INTO guild_members VALUES
    (3301, 8,  990, '2025-07-10 18:00:00'),
    (3302, 9, NULL, '2025-09-30 20:10:00'),
    (3303, 9, NULL, '2025-09-30 20:12:00'),
    (3304, 9, NULL, '2025-09-30 20:31:00'),
    (3305, 10, 1240, '2025-07-22 19:40:00'),
    (3306, 10, 1240, '2025-07-23 21:05:00'),
    (3307, 11,    0, '2025-09-12 17:15:00');
