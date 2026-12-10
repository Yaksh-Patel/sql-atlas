-- bool_and over an on-time flag, with COALESCE turning a shipment still out (NULL flag) into false, because bool_and skips NULLs.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.promised_date BETWEEN DATE '2025-06-01' AND DATE '2025-06-30'
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
   AND bool_and(COALESCE(s.delivered_at < s.promised_date + 1, false))
ORDER BY deliveries DESC, d.driver_id;
