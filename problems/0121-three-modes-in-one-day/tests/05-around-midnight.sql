-- name: Around midnight
-- checks: A match starting at 23:50 belongs to that day though it ends the next; one starting at 00:00 belongs to the day that begins. Three modes within an hour across midnight are not three in one day.
INSERT INTO matches VALUES
    (800501, 'ranked', '2025-06-10 21:00:00', '2025-06-10 21:12:00'),
    (800506, 'casual', '2025-06-10 22:00:00', '2025-06-10 22:12:00'),
    (800504, 'gem_rush', '2025-06-10 23:50:00', '2025-06-11 00:10:00'),
    (800502, 'duos', '2025-06-11 00:00:00', '2025-06-11 00:12:00'),
    (800507, 'casual', '2025-06-11 00:15:00', '2025-06-11 00:27:00'),
    (800505, 'blackout', '2025-06-11 23:59:00', '2025-06-12 00:14:00'),
    (800503, 'ranked', '2025-06-12 08:00:00', '2025-06-12 08:12:00');

INSERT INTO match_players VALUES
    (800501, 3401, 'loss'),
    (800501, 3402, 'loss'),
    (800506, 3401, 'loss'),
    (800504, 3401, 'loss'),
    (800504, 3402, 'loss'),
    (800504, 3403, 'loss'),
    (800502, 3402, 'loss'),
    (800502, 3403, 'loss'),
    (800502, 3404, 'loss'),
    (800507, 3403, 'loss'),
    (800507, 3404, 'loss'),
    (800505, 3404, 'loss'),
    (800503, 3403, 'loss');
