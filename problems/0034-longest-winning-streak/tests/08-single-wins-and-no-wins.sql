-- name: Single wins and no wins
-- checks: A player whose wins are all single matches gets a streak of 1 (the earliest) with first_match_at = last_match_at; players with no 2502 wins (only losses and draws, or wins only in other seasons) are left out; a player who never lost has one streak of all their matches.
INSERT INTO seasons VALUES
    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),
    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),
    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');

INSERT INTO matches VALUES
    (800801, '2025-04-18 20:00:00'),
    (800802, '2025-04-19 20:00:00'),
    (800803, '2025-04-20 20:00:00'),
    (800804, '2025-04-21 20:00:00'),
    (800805, '2025-02-14 20:00:00'),
    (800806, '2025-08-14 20:00:00'),
    (800807, '2025-05-01 20:00:00'),
    (800808, '2025-05-02 20:00:00'),
    (800809, '2025-05-03 20:00:00'),
    (800810, '2025-05-04 20:00:00'),
    (800811, '2025-05-06 20:00:00');

INSERT INTO match_players VALUES
    (800801, 3701, 'draw'),
    (800801, 3702, 'draw'),
    (800802, 3701, 'draw'),
    (800802, 3702, 'draw'),
    (800803, 3702, 'win'),
    (800803, 3701, 'left_early'),
    (800804, 3702, 'loss'),
    (800805, 3701, 'win'),
    (800806, 3701, 'win'),
    (800807, 3703, 'win'),
    (800808, 3703, 'win'),
    (800808, 3702, 'loss'),
    (800809, 3703, 'win'),
    (800810, 3703, 'win'),
    (800810, 3704, 'left_early'),
    (800803, 3704, 'loss'),
    (800811, 3702, 'win');
