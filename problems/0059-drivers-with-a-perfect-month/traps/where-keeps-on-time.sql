-- Filters out the late and undelivered shipments in WHERE before grouping, so nothing late is left to see: any driver with 5 on-time shipments looks perfect.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.promised_date >= DATE '2025-06-01'
  AND s.promised_date <  DATE '2025-07-01'
  AND s.delivered_at::date <= s.promised_date
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
ORDER BY deliveries DESC, d.driver_id;
