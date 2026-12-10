-- Casts the pickup time to a date so BETWEEN takes whole days, and uses IS DISTINCT FROM, which treats NULL as a value that is not 'delivered'.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at::date BETWEEN DATE '2025-03-01' AND DATE '2025-03-31'
  AND status IS DISTINCT FROM 'delivered'
ORDER BY picked_up_at, shipment_id;
