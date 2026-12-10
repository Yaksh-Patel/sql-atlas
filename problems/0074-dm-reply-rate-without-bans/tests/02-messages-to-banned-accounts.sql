-- name: Messages to banned accounts
-- checks: Members keep messaging accounts that were already banned; those messages don't count even though the sender is fine, and neither do the banned accounts' own messages.
INSERT INTO users VALUES
    (4101, 'pickle_pantry',  NULL),
    (4102, 'moss_and_stone', NULL),
    (4103, 'bonsai_bea',     NULL),
    (4104, 'freecoins_now',  '2025-04-28 06:00:00'),
    (4105, 'giveaway_desk',  '2025-05-06 12:00:00');
INSERT INTO direct_messages VALUES
    (1101001, 4101, 4102, '2025-05-06 09:10:00', NULL),
    (1101002, 4102, 4101, '2025-05-06 09:31:12', 1101001),
    (1101003, 4101, 4104, '2025-05-06 10:02:40', NULL),
    (1101004, 4103, 4104, '2025-05-06 10:05:00', NULL),
    (1101005, 4104, 4103, '2025-05-06 10:05:30', 1101004),
    (1101006, 4102, 4104, '2025-05-06 14:17:09', NULL),
    (1101007, 4103, 4105, '2025-05-06 11:50:00', NULL),
    (1101008, 4105, 4103, '2025-05-06 11:58:00', 1101007),
    (1101009, 4101, 4105, '2025-05-07 08:00:00', NULL),
    (1101010, 4105, 4101, '2025-05-07 08:00:20', 1101009),
    (1101011, 4102, 4103, '2025-05-07 19:22:45', NULL),
    (1101012, 4103, 4105, '2025-05-07 20:40:00', NULL);
