-- name: Heavy and light parcels
-- checks: The heaviest parcel is found by number, not as text: 12.0 beats 9.5, and 25.0 beats 3.5.
INSERT INTO depots VALUES
    (2, 'Harbourside'),
    (3, 'Fenwick Road');
INSERT INTO shipments VALUES
    (50401, 2, 'standard', '2025-08-04 08:45:00', '[{"weight_kg": 9.5, "fragile": false}, {"weight_kg": 12.0, "fragile": false}]'),
    (50402, 2, 'express',  '2025-08-04 11:00:00', '[{"weight_kg": 3, "fragile": true}]'),
    (50403, 3, 'standard', '2025-08-04 09:30:00', '[{"weight_kg": 25.0, "fragile": false}, {"weight_kg": 3.5, "fragile": false}]'),
    (50404, 3, 'next_day', '2025-08-04 14:15:00', '[{"weight_kg": 0.35, "fragile": true}, {"weight_kg": 8.8, "fragile": false}]');
