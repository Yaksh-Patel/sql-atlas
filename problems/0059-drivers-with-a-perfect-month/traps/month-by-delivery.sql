-- Puts a shipment in June by when it was delivered, not by its promised date: shipments still out vanish, and shipments delivered across the month boundary land in the wrong month.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.delivered_at >= TIMESTAMP '2025-06-01 00:00:00'
  AND s.delivered_at <  TIMESTAMP '2025-07-01 00:00:00'
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE s.delivered_at::date > s.promised_date) = 0
ORDER BY deliveries DESC, d.driver_id;
