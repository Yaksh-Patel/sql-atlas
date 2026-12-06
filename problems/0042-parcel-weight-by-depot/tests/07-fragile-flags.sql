-- name: Fragile flags
-- checks: Only "fragile": true counts as fragile; false and a missing key both mean not fragile.
INSERT INTO depots VALUES
    (6, 'Ashby Cross'),
    (7, 'Wrenfield');
INSERT INTO shipments VALUES
    (50601, 6, 'standard', '2025-10-06 08:00:00', '[{"weight_kg": 2.0, "fragile": false}, {"weight_kg": 2.0, "fragile": false}, {"weight_kg": 1.1, "fragile": true}]'),
    (50602, 6, 'express',  '2025-10-06 12:30:00', '[{"weight_kg": 5.0}]'),
    (50603, 7, 'standard', '2025-10-06 09:45:00', '[{"weight_kg": 0.7, "fragile": false}, {"weight_kg": 3.3, "fragile": false}]'),
    (50604, 7, 'next_day', '2025-10-06 16:20:00', '[{"weight_kg": 6.5, "fragile": true}, {"weight_kg": 2.4, "fragile": true}]');
