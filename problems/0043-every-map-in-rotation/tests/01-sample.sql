-- name: Sample
-- checks: The example from the statement.
INSERT INTO players VALUES
    (3001, 'mossback'),
    (3002, 'kitefall'),
    (3003, 'pellucid'),
    (3004, 'tarnwhistle'),
    (3005, 'quietgale'),
    (3006, 'emberline');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Old Mill',        true),
    (5, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800101, 1,    'ranked', '2025-05-02 19:00:00'),
    (800102, 2,    'ranked', '2025-05-02 19:30:00'),
    (800103, 3,    'casual', '2025-05-03 20:00:00'),
    (800104, 4,    'ranked', '2025-05-04 18:45:00'),
    (800105, 5,    'ranked', '2024-11-20 21:00:00'),
    (800106, NULL, 'custom', '2025-05-05 22:10:00'),
    (800107, 1,    'casual', '2025-05-06 19:15:00'),
    (800108, 3,    'ranked', '2025-05-07 20:40:00'),
    (800109, 2,    'casual', '2025-05-08 18:20:00'),
    (800110, 4,    'ranked', '2025-05-09 21:05:00'),
    (800111, 1,    'ranked', '2025-05-10 19:50:00');

INSERT INTO match_players VALUES
    (800101, 3001, 'win'),
    (800101, 3002, 'loss'),
    (800102, 3001, 'loss'),
    (800102, 3002, 'win'),
    (800103, 3001, 'win'),
    (800103, 3002, 'loss'),
    (800104, 3001, 'draw'),
    (800104, 3004, 'draw'),
    (800105, 3002, 'win'),
    (800105, 3004, 'loss'),
    (800106, 3003, 'win'),
    (800106, 3004, 'loss'),
    (800107, 3001, 'left_early'),
    (800107, 3002, 'win'),
    (800108, 3003, 'win'),
    (800109, 3003, 'loss'),
    (800109, 3005, 'win'),
    (800110, 3003, 'left_early'),
    (800110, 3004, 'win'),
    (800111, 3003, 'win'),
    (800111, 3002, 'loss');
