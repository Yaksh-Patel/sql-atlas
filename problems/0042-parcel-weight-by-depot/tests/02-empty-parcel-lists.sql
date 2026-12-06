-- name: Empty parcel lists
-- checks: A shipment with parcels = [] still counts as a shipment with 0 parcels, including at a depot whose only shipments are empty.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside'),
    (5, 'Castle Quay');
INSERT INTO shipments VALUES
    (50101, 1, 'standard', '2025-05-12 08:00:00', '[{"weight_kg": 5.5, "fragile": false}]'),
    (50102, 1, 'standard', '2025-05-12 09:30:00', '[]'),
    (50103, 1, 'express',  '2025-05-12 10:45:00', '[]'),
    (50104, 2, 'next_day', '2025-05-12 11:15:00', '[]'),
    (50105, 2, 'standard', '2025-05-12 15:50:00', '[]'),
    (50106, 5, 'express',  '2025-05-12 12:00:00', '[{"weight_kg": 1.5, "fragile": true}, {"weight_kg": 2.0, "fragile": false}]');
