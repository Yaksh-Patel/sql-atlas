-- name: A rotation map nobody has played
-- checks: A new rotation map with no matches yet still has to be played, so nobody qualifies: the target comes from the maps table, not from the maps that appear in matches.
INSERT INTO players VALUES
    (3401, 'foxglint'),
    (3402, 'harrowby'),
    (3403, 'mirefinch');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Old Mill',        true),
    (5, 'Glasshouse',      true),
    (6, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800501, 1,    'ranked', '2025-09-01 19:00:00'),
    (800502, 2,    'ranked', '2025-09-01 19:30:00'),
    (800503, 3,    'casual', '2025-09-02 20:00:00'),
    (800504, 4,    'ranked', '2025-09-03 18:45:00'),
    (800505, 1,    'ranked', '2025-09-04 21:00:00'),
    (800506, 6,    'ranked', '2024-08-15 20:00:00'),
    (800507, NULL, 'custom', '2025-09-05 22:30:00'),
    (800508, 2,    'casual', '2025-09-06 17:20:00');

INSERT INTO match_players VALUES
    (800501, 3401, 'win'),
    (800501, 3403, 'loss'),
    (800502, 3401, 'loss'),
    (800503, 3401, 'win'),
    (800503, 3402, 'loss'),
    (800504, 3401, 'draw'),
    (800504, 3402, 'draw'),
    (800505, 3402, 'win'),
    (800505, 3403, 'loss'),
    (800506, 3402, 'win'),
    (800507, 3402, 'loss'),
    (800508, 3402, 'win');
