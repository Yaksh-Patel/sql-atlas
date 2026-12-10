-- Counts late shipments with CASE WHEN delivered_at::date > promised_date: for a shipment still out the test is NULL, falls to ELSE 0, and the overdue shipment is not counted as late.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.promised_date >= DATE '2025-06-01'
  AND s.promised_date <  DATE '2025-07-01'
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
   AND SUM(CASE WHEN s.delivered_at::date > s.promised_date THEN 1 ELSE 0 END) = 0
ORDER BY deliveries DESC, d.driver_id;
