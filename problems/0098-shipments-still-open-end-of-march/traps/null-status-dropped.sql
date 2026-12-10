-- Filters with status <> 'delivered': for a NULL status the comparison is unknown, not true, so shipments with no tracking scan yet are dropped.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at >= TIMESTAMP '2025-03-01 00:00:00'
  AND picked_up_at <  TIMESTAMP '2025-04-01 00:00:00'
  AND status <> 'delivered'
ORDER BY picked_up_at, shipment_id;
