-- name: Two wins with the same start time
-- checks: Two of a player's wins that started at the same moment are two matches of the streak, not one.
INSERT INTO seasons VALUES
    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),
    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),
    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');

INSERT INTO matches VALUES
    (801101, '2025-05-10 20:00:00'),
    (801102, '2025-05-10 20:00:00'),
    (801103, '2025-05-10 20:30:00'),
    (801104, '2025-05-11 20:00:00'),
    (801105, '2025-05-11 20:30:00');

INSERT INTO match_players VALUES
    (801101, 3901, 'win'),
    (801102, 3901, 'win'),
    (801103, 3901, 'win'),
    (801104, 3901, 'loss'),
    (801104, 3902, 'win'),
    (801105, 3902, 'win'),
    (801105, 3901, 'left_early');
