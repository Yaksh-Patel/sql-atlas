-- name: Retired maps
-- checks: Retired maps are not part of the target and don't count towards it: a player who skipped them can still qualify, and one who played a retired map instead of a rotation map does not.
INSERT INTO players VALUES
    (3301, 'ashgrove'),
    (3302, 'tinpike'),
    (3303, 'cobaltwren'),
    (3304, 'duskmallow');

INSERT INTO maps VALUES
    (1, 'Hollow Spire',    false),
    (2, 'Saltmarsh Docks', true),
    (3, 'Cinder Quarry',   true),
    (4, 'Frostvault',      true),
    (5, 'Old Mill',        false);

INSERT INTO matches VALUES
    (800401, 1, 'ranked', '2024-09-14 20:00:00'),
    (800402, 5, 'ranked', '2024-12-03 19:30:00'),
    (800403, 2, 'ranked', '2025-08-01 18:00:00'),
    (800404, 3, 'casual', '2025-08-02 18:40:00'),
    (800405, 4, 'ranked', '2025-08-03 21:00:00'),
    (800406, 2, 'ranked', '2025-08-04 20:15:00'),
    (800407, 3, 'ranked', '2025-08-05 19:00:00'),
    (800408, 4, 'casual', '2025-08-06 22:00:00'),
    (800409, 1, 'casual', '2024-09-20 17:45:00');

INSERT INTO match_players VALUES
    (800401, 3301, 'win'),
    (800402, 3301, 'loss'),
    (800402, 3304, 'win'),
    (800403, 3301, 'win'),
    (800404, 3301, 'loss'),
    (800405, 3301, 'draw'),
    (800405, 3304, 'draw'),
    (800406, 3302, 'win'),
    (800406, 3303, 'loss'),
    (800407, 3302, 'loss'),
    (800407, 3303, 'win'),
    (800408, 3303, 'win'),
    (800409, 3302, 'win');
