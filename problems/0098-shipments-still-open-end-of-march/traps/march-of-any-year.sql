-- Checks only the month number (EXTRACT(MONTH ...) = 3), so open shipments from March 2024 come along too.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE EXTRACT(MONTH FROM picked_up_at) = 3
  AND (status IS NULL OR status <> 'delivered')
ORDER BY picked_up_at, shipment_id;
