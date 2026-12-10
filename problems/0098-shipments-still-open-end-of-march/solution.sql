SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at >= TIMESTAMP '2025-03-01 00:00:00'
  AND picked_up_at <  TIMESTAMP '2025-04-01 00:00:00'
  AND (status IS NULL OR status <> 'delivered')
ORDER BY picked_up_at, shipment_id;
