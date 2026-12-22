-- name: Nobody qualifies
-- checks: Four modes are played in the day, but no single player has more than two: the answer is empty.
INSERT INTO matches VALUES
    (800801, 'ranked', '2025-06-18 10:00:00', '2025-06-18 10:10:00'),
    (800802, 'casual', '2025-06-18 11:00:00', '2025-06-18 11:10:00'),
    (800803, 'duos', '2025-06-18 12:00:00', '2025-06-18 12:10:00'),
    (800804, 'blackout', '2025-06-18 13:00:00', '2025-06-18 13:10:00');

INSERT INTO match_players VALUES
    (800801, 3701, 'loss'),
    (800801, 3702, 'loss'),
    (800802, 3702, 'loss'),
    (800802, 3703, 'loss'),
    (800803, 3703, 'loss'),
    (800803, 3704, 'loss'),
    (800804, 3704, 'loss'),
    (800804, 3701, 'loss');
