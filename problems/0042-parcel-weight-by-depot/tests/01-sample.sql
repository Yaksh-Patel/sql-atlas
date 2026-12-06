-- name: Sample
-- checks: The example from the statement: an empty parcels array, an unweighed parcel, a parcel over 10 kg, a fragile flag set to false, and a depot with no shipments.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside'),
    (3, 'Fenwick Road'),
    (4, 'Millbrook');
INSERT INTO shipments VALUES
    (50001, 1, 'standard', '2025-04-07 08:15:00', '[{"weight_kg": 2.5, "fragile": true}, {"weight_kg": 9.5, "fragile": false}]'),
    (50002, 1, 'express',  '2025-04-07 09:40:00', '[{"weight_kg": 12.0}]'),
    (50003, 1, 'next_day', '2025-04-07 11:05:00', '[]'),
    (50004, 2, 'standard', '2025-04-07 08:30:00', '[{"weight_kg": 0.8, "fragile": true}, {"weight_kg": 1.25, "fragile": true}, {"weight_kg": 4.0}]'),
    (50005, 2, 'standard', '2025-04-07 13:20:00', '[{"fragile": false}]'),
    (50006, 3, 'express',  '2025-04-07 10:10:00', '[{"weight_kg": 7.75, "fragile": false}]'),
    (50007, 3, 'standard', '2025-04-07 14:45:00', '[{"weight_kg": 3.2}, {"weight_kg": 3.2}]'),
    (50008, 3, 'next_day', '2025-04-07 16:00:00', '[]');
