-- Writes status <> 'delivered' OR status IS NULL AND <dates> with no brackets: AND binds first, so every open shipment with a status is kept, whatever month it was picked up in.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE status <> 'delivered' OR status IS NULL
  AND picked_up_at >= TIMESTAMP '2025-03-01 00:00:00'
  AND picked_up_at <  TIMESTAMP '2025-04-01 00:00:00'
ORDER BY picked_up_at, shipment_id;
