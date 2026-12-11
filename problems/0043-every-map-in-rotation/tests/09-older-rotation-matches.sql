-- name: Rotation maps played in earlier years
-- checks: A match on a rotation map counts whenever it was played: a player who covered part of the rotation in 2023 and 2024 still qualifies, and those matches are in rotation_matches.
INSERT INTO players VALUES
    (3701, 'heronwick'),
    (3702, 'larchbound'),
    (3703, 'sedgefire');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800901, 1, 'ranked', '2023-11-18 20:00:00'),
    (800902, 2, 'casual', '2024-06-09 19:15:00'),
    (800903, 4, 'ranked', '2024-06-10 21:00:00'),
    (800904, 3, 'ranked', '2025-02-01 18:30:00'),
    (800905, 2, 'ranked', '2025-02-02 20:45:00'),
    (800906, 1, 'ranked', '2025-02-03 19:00:00'),
    (800907, 3, 'casual', '2025-02-04 22:10:00');

INSERT INTO match_players VALUES
    (800901, 3701, 'win'),
    (800902, 3701, 'loss'),
    (800903, 3701, 'win'),
    (800903, 3703, 'loss'),
    (800904, 3701, 'draw'),
    (800904, 3702, 'draw'),
    (800905, 3701, 'win'),
    (800905, 3702, 'loss'),
    (800906, 3702, 'win'),
    (800906, 3703, 'loss'),
    (800907, 3703, 'win');
