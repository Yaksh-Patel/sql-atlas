-- name: Repeat matches on the same map
-- checks: Players who play some maps many times reach the number of rotation maps in matches without covering the rotation; only different maps count, and rotation_matches still counts every match.
INSERT INTO players VALUES
    (3101, 'brindlecrow'),
    (3102, 'saltpetal'),
    (3103, 'ironmoth'),
    (3104, 'lanternjaw');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Old Mill',        true),
    (5, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800201, 1, 'ranked', '2025-06-01 19:00:00'),
    (800202, 1, 'ranked', '2025-06-01 19:30:00'),
    (800203, 1, 'casual', '2025-06-02 20:00:00'),
    (800204, 2, 'ranked', '2025-06-02 20:30:00'),
    (800205, 2, 'casual', '2025-06-03 18:00:00'),
    (800206, 3, 'ranked', '2025-06-03 18:40:00'),
    (800207, 4, 'ranked', '2025-06-04 21:00:00'),
    (800208, 4, 'casual', '2025-06-05 21:00:00'),
    (800209, 2, 'ranked', '2025-06-06 19:00:00'),
    (800210, 3, 'ranked', '2025-06-06 19:45:00'),
    (800211, 4, 'ranked', '2025-06-07 20:00:00');

INSERT INTO match_players VALUES
    (800201, 3101, 'win'),
    (800201, 3102, 'loss'),
    (800202, 3101, 'win'),
    (800202, 3103, 'loss'),
    (800203, 3101, 'loss'),
    (800203, 3103, 'win'),
    (800204, 3101, 'draw'),
    (800204, 3102, 'draw'),
    (800205, 3101, 'win'),
    (800205, 3103, 'loss'),
    (800206, 3101, 'loss'),
    (800206, 3102, 'win'),
    (800207, 3102, 'win'),
    (800207, 3104, 'loss'),
    (800208, 3102, 'loss'),
    (800208, 3104, 'win'),
    (800209, 3102, 'win'),
    (800210, 3103, 'win'),
    (800210, 3104, 'loss'),
    (800211, 3103, 'loss'),
    (800211, 3104, 'win');
