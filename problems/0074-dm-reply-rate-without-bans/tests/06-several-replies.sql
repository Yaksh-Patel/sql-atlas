-- name: Several replies to one message
-- checks: A message answered three times counts once, a reply sent after the week or by an account banned since still marks the message as replied, and a reply that is itself answered counts as replied too.
INSERT INTO users VALUES
    (4501, 'pottery_pip',   NULL),
    (4502, 'fern_gully',    NULL),
    (4503, 'yarnbarn_yu',   '2025-05-20 10:00:00'),
    (4504, 'chutney_chen',  NULL);
INSERT INTO direct_messages VALUES
    (1105001, 4501, 4502, '2025-05-07 10:00:00', NULL),
    (1105002, 4502, 4501, '2025-05-07 10:05:00', 1105001),
    (1105003, 4502, 4501, '2025-05-07 10:06:10', 1105001),
    (1105004, 4502, 4501, '2025-05-07 10:09:45', 1105001),
    (1105005, 4501, 4503, '2025-05-07 16:30:00', NULL),
    (1105006, 4501, 4504, '2025-05-07 17:00:00', NULL),
    (1105007, 4504, 4503, '2025-05-09 20:15:00', NULL),
    (1105008, 4503, 4504, '2025-05-21 08:00:00', 1105007),
    (1105009, 4502, 4504, '2025-05-09 21:00:00', NULL),
    (1105010, 4504, 4502, '2025-05-09 21:40:00', 1105009),
    (1105011, 4502, 4504, '2025-05-09 21:42:30', 1105010),
    (1105012, 4504, 4501, '2025-05-09 22:10:00', NULL);
