-- Uses BETWEEN '2025-03-01' AND '2025-03-31' on the timestamp: the upper bound means 31 March at 00:00:00, so pickups later that day are missed.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at BETWEEN '2025-03-01' AND '2025-03-31'
  AND (status IS NULL OR status <> 'delivered')
ORDER BY picked_up_at, shipment_id;
