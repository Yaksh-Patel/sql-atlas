-- name: Banned after the messages
-- checks: Accounts banned after the week, or on its last day, still count for every message sent before their ban; a ban is about the moment, not the account.
INSERT INTO users VALUES
    (4301, 'balcony_herbs',  NULL),
    (4302, 'pressed_petals', NULL),
    (4303, 'stitchcraft_ed', '2025-07-01 08:00:00'),
    (4304, 'sourdough_sam',  '2025-05-11 21:00:00'),
    (4305, 'teasel_tom',     '2024-11-02 17:00:00');
INSERT INTO direct_messages VALUES
    (1103001, 4303, 4301, '2025-05-05 12:00:00', NULL),
    (1103002, 4301, 4303, '2025-05-05 12:14:00', 1103001),
    (1103003, 4303, 4302, '2025-05-05 15:40:11', NULL),
    (1103004, 4301, 4302, '2025-05-05 18:02:39', NULL),
    (1103005, 4304, 4302, '2025-05-10 09:30:00', NULL),
    (1103006, 4302, 4304, '2025-05-10 10:01:00', 1103005),
    (1103007, 4304, 4301, '2025-05-10 10:45:00', NULL),
    (1103008, 4304, 4302, '2025-05-11 20:59:00', 1103006),
    (1103009, 4302, 4304, '2025-05-11 21:20:00', 1103008),
    (1103010, 4301, 4302, '2025-05-11 08:00:00', NULL),
    (1103011, 4305, 4301, '2025-05-11 08:30:00', NULL);
