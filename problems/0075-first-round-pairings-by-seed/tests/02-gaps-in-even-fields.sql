-- name: Gaps in even fields
-- checks: Withdrawals leave gaps at odd and even seeds, so pairing by seed number puts the wrong players together; players are paired by their position among the remaining entrants.
INSERT INTO tournament_entries VALUES
    (201, 3101, 1, NULL),
    (201, 3102, 2, '2025-06-06 17:00:00'),
    (201, 3103, 3, NULL),
    (201, 3104, 4, NULL),
    (201, 3105, 5, NULL),
    (201, 3106, 6, NULL),
    (201, 3107, 7, '2025-06-07 08:30:00'),
    (201, 3108, 8, NULL),
    (201, 3109, 9, NULL),
    (201, 3110, 10, NULL),
    (202, 3121, 1, NULL),
    (202, 3122, 2, NULL),
    (202, 3123, 3, '2025-06-05 22:15:00'),
    (202, 3124, 4, NULL),
    (202, 3125, 5, '2025-06-06 10:00:00'),
    (202, 3126, 6, NULL);
