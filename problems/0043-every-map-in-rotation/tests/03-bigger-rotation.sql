-- name: A rotation of six maps
-- checks: The target is the number of maps in rotation in this data (six), not a fixed number: four or five different maps are not enough, and a retired map does not make up for a missing rotation map.
INSERT INTO players VALUES
    (3201, 'velvetaxe'),
    (3202, 'pebblequill'),
    (3203, 'stormgilt'),
    (3204, 'nettlebrook');

INSERT INTO maps VALUES
    (1, 'Saltmarsh Docks', true),
    (2, 'Cinder Quarry',   true),
    (3, 'Frostvault',      true),
    (4, 'Old Mill',        true),
    (5, 'Brackenfold',     true),
    (6, 'Glasshouse',      true),
    (7, 'Hollow Spire',    false);

INSERT INTO matches VALUES
    (800301, 1, 'ranked', '2025-07-01 19:00:00'),
    (800302, 2, 'ranked', '2025-07-01 19:40:00'),
    (800303, 3, 'casual', '2025-07-02 20:10:00'),
    (800304, 4, 'ranked', '2025-07-03 18:30:00'),
    (800305, 5, 'ranked', '2025-07-04 21:00:00'),
    (800306, 6, 'casual', '2025-07-05 17:15:00'),
    (800307, 7, 'ranked', '2024-10-12 20:00:00'),
    (800308, 1, 'ranked', '2025-07-06 19:00:00'),
    (800309, 2, 'casual', '2025-07-06 19:35:00'),
    (800310, 3, 'ranked', '2025-07-07 20:20:00'),
    (800311, 4, 'ranked', '2025-07-08 21:10:00'),
    (800312, 5, 'casual', '2025-07-09 18:50:00');

INSERT INTO match_players VALUES
    (800301, 3201, 'win'),
    (800301, 3203, 'loss'),
    (800302, 3201, 'loss'),
    (800302, 3203, 'win'),
    (800303, 3201, 'win'),
    (800303, 3203, 'loss'),
    (800304, 3201, 'draw'),
    (800304, 3204, 'draw'),
    (800305, 3201, 'loss'),
    (800305, 3204, 'win'),
    (800306, 3201, 'win'),
    (800306, 3204, 'loss'),
    (800307, 3203, 'win'),
    (800308, 3202, 'win'),
    (800308, 3204, 'loss'),
    (800309, 3202, 'loss'),
    (800309, 3204, 'win'),
    (800310, 3202, 'win'),
    (800310, 3204, 'left_early'),
    (800311, 3202, 'loss'),
    (800311, 3203, 'win'),
    (800312, 3203, 'loss'),
    (800312, 3204, 'win');
