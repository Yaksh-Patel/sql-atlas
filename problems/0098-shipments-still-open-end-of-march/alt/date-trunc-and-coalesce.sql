-- Truncates each pickup to its month and compares with March 2025, and swaps a NULL status for an empty string before the <> test.
SELECT shipment_id, origin_depot_id, picked_up_at, status
FROM shipments
WHERE date_trunc('month', picked_up_at) = TIMESTAMP '2025-03-01'
  AND COALESCE(status, '') <> 'delivered'
ORDER BY picked_up_at, shipment_id;
