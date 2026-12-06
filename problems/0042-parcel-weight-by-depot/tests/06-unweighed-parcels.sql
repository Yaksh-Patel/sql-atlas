-- name: Unweighed parcels
-- checks: A parcel with no weight_kg (or "weight_kg": null) counts as a parcel but adds no weight; a depot with only unweighed parcels has a total of 0 and a NULL heaviest parcel.
INSERT INTO depots VALUES
    (4, 'Millbrook'),
    (5, 'Castle Quay');
INSERT INTO shipments VALUES
    (50501, 4, 'standard', '2025-09-01 08:20:00', '[{"fragile": true}, {"fragile": false}]'),
    (50502, 4, 'express',  '2025-09-01 10:35:00', '[{"weight_kg": null, "fragile": false}]'),
    (50503, 5, 'standard', '2025-09-01 09:10:00', '[{"weight_kg": 4.6, "fragile": false}, {"fragile": true}]'),
    (50504, 5, 'next_day', '2025-09-01 15:55:00', '[{"weight_kg": 1.4}]');
