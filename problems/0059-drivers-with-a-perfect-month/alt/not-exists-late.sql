-- Counts June shipments per driver with HAVING, and rules out any driver who has a late or undelivered June shipment with NOT EXISTS.
WITH june AS (
    SELECT *
    FROM shipments
    WHERE promised_date >= DATE '2025-06-01'
      AND promised_date <  DATE '2025-07-01'
)
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN june j ON j.driver_id = d.driver_id
WHERE NOT EXISTS (
    SELECT 1
    FROM june l
    WHERE l.driver_id = d.driver_id
      AND (l.delivered_at IS NULL OR l.delivered_at >= l.promised_date + 1)
)
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
ORDER BY deliveries DESC, d.driver_id;
