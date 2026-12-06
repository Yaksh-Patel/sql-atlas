-- name: Many parcels per shipment
-- checks: A shipment with five parcels counts as one shipment and five parcels; unnesting fans out, so shipments must be counted distinctly.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (8, 'Old Mill Lane');
INSERT INTO shipments VALUES
    (50301, 1, 'standard', '2025-07-14 08:10:00', '[{"weight_kg": 1.0, "fragile": false}, {"weight_kg": 1.0, "fragile": false}, {"weight_kg": 1.5, "fragile": false}, {"weight_kg": 2.0, "fragile": true}, {"weight_kg": 0.5, "fragile": false}]'),
    (50302, 1, 'express',  '2025-07-14 12:40:00', '[{"weight_kg": 4.5, "fragile": false}, {"weight_kg": 4.5, "fragile": false}]'),
    (50303, 8, 'standard', '2025-07-14 09:25:00', '[{"weight_kg": 6.0, "fragile": true}, {"weight_kg": 2.25, "fragile": true}, {"weight_kg": 3.75, "fragile": false}]'),
    (50304, 8, 'next_day', '2025-07-14 17:05:00', '[{"weight_kg": 0.9, "fragile": false}]');
