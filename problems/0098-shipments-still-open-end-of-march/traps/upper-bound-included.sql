-- Ends the month with <= '2025-04-01', so a pickup at exactly midnight on 1 April counts as March.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE picked_up_at >= '2025-03-01'
  AND picked_up_at <= '2025-04-01'
  AND (status IS NULL OR status <> 'delivered')
ORDER BY picked_up_at, shipment_id;
