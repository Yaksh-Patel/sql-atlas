-- name: Any result counts
-- checks: Leaving early, drawing, and a match still going on (no end time and no result yet) all count as playing the mode.
INSERT INTO matches VALUES
    (800601, 'ranked', '2025-06-12 18:00:00', '2025-06-12 18:12:00'),
    (800603, 'casual', '2025-06-12 18:30:00', '2025-06-12 18:42:00'),
    (800605, 'duos', '2025-06-12 19:00:00', '2025-06-12 19:12:00'),
    (800602, 'blackout', '2025-06-12 20:00:00', NULL),
    (800604, 'casual', '2025-06-12 17:00:00', '2025-06-12 17:12:00');

INSERT INTO match_players VALUES
    (800601, 3501, 'left_early'),
    (800601, 3502, 'draw'),
    (800601, 3503, 'win'),
    (800603, 3501, 'left_early'),
    (800603, 3502, 'draw'),
    (800603, 3503, 'win'),
    (800605, 3501, 'left_early'),
    (800605, 3502, 'win'),
    (800602, 3503, NULL),
    (800602, 3504, NULL),
    (800604, 3504, 'left_early');
