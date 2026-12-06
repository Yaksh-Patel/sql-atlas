-- name: Depots without shipments
-- checks: Every depot gets a row; one with no shipments shows 0 shipments, 0 parcels, 0 kg, a NULL heaviest parcel and 0 fragile parcels.
INSERT INTO depots VALUES
    (3, 'Fenwick Road'),
    (4, 'Millbrook'),
    (6, 'Ashby Cross'),
    (7, 'Wrenfield');
INSERT INTO shipments VALUES
    (50201, 4, 'standard', '2025-06-02 09:00:00', '[{"weight_kg": 3.0, "fragile": true}, {"weight_kg": 6.4, "fragile": false}]'),
    (50202, 4, 'express',  '2025-06-02 13:30:00', '[{"weight_kg": 0.6, "fragile": false}]'),
    (50203, 6, 'next_day', '2025-06-02 10:20:00', '[{"weight_kg": 8.25, "fragile": true}]');
