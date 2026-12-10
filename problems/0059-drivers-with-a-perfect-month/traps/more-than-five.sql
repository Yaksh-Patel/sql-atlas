-- HAVING COUNT(*) > 5 instead of >= 5: a driver with exactly 5 deliveries, all on time, is left out.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.promised_date >= DATE '2025-06-01'
  AND s.promised_date <  DATE '2025-07-01'
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) > 5
   AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL
                           OR s.delivered_at::date > s.promised_date) = 0
ORDER BY deliveries DESC, d.driver_id;
