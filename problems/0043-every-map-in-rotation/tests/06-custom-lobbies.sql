-- name: Matches with no map
-- checks: Matches with a NULL map_id neither count as a map nor stop a player qualifying, and they are not in rotation_matches; a custom match on a rotation map does count.
INSERT INTO players VALUES
    (3501, 'gorsecap'),
    (3502, 'riverlynx'),
    (3503, 'oakenshade'),
    (3504, 'saffronpike');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Old Mill',        true),
    (5, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800601, NULL, 'custom', '2025-10-01 21:00:00'),
    (800602, NULL, 'custom', '2025-10-02 21:30:00'),
    (800603, 1,    'ranked', '2025-10-03 19:00:00'),
    (800604, 2,    'ranked', '2025-10-03 19:40:00'),
    (800605, 3,    'casual', '2025-10-04 20:10:00'),
    (800606, 4,    'ranked', '2025-10-05 18:00:00'),
    (800607, NULL, 'custom', '2025-10-06 22:45:00'),
    (800608, 1,    'custom', '2025-10-07 20:00:00'),
    (800609, 3,    'ranked', '2025-10-08 19:20:00');

INSERT INTO match_players VALUES
    (800601, 3501, 'win'),
    (800601, 3502, 'loss'),
    (800602, 3501, 'loss'),
    (800603, 3501, 'win'),
    (800603, 3503, 'loss'),
    (800604, 3502, 'win'),
    (800604, 3503, 'loss'),
    (800605, 3502, 'loss'),
    (800606, 3502, 'win'),
    (800607, 3502, 'draw'),
    (800607, 3503, 'draw'),
    (800608, 3502, 'win'),
    (800609, 3503, 'win');
