-- name: At the moment of the ban
-- checks: A message sent at exactly banned_at counts as banned on either side, one sent a second earlier counts, and a backdated ban rules out messages already sent after it.
INSERT INTO users VALUES
    (4201, 'jam_and_chutney', NULL),
    (4202, 'woodturner_kit',  NULL),
    (4203, 'craftdeals_hub',  '2025-05-09 15:30:00'),
    (4204, 'linkdrop_77',     '2025-05-07 00:00:00'),
    (4205, 'cactus_carmen',   NULL);
INSERT INTO direct_messages VALUES
    (1102001, 4203, 4201, '2025-05-09 15:29:59', NULL),
    (1102002, 4201, 4203, '2025-05-09 15:30:00', 1102001),
    (1102003, 4203, 4202, '2025-05-09 15:30:00', NULL),
    (1102004, 4202, 4205, '2025-05-09 15:31:00', NULL),
    (1102005, 4205, 4202, '2025-05-09 16:02:18', 1102004),
    (1102006, 4204, 4205, '2025-05-06 23:59:59', NULL),
    (1102007, 4205, 4204, '2025-05-07 00:00:00', 1102006),
    (1102008, 4204, 4201, '2025-05-07 00:00:00', NULL),
    (1102009, 4204, 4202, '2025-05-08 13:45:00', NULL),
    (1102010, 4202, 4204, '2025-05-08 14:10:30', 1102009),
    (1102011, 4201, 4205, '2025-05-07 18:20:00', NULL),
    (1102012, 4205, 4201, '2025-05-07 18:21:07', 1102011),
    (1102013, 4202, 4201, '2025-05-07 21:03:44', NULL);
