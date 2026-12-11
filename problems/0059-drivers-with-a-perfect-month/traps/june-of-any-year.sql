-- Picks June by month number alone, so a late June shipment from another year spoils a driver's June 2025.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE EXTRACT(MONTH FROM s.promised_date) = 6
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL
                           OR s.delivered_at::date > s.promised_date) = 0
ORDER BY deliveries DESC, d.driver_id;
