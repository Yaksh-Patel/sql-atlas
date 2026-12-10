-- Late is delivered_at > the next midnight (> instead of >=), so a hand-over at exactly 00:00 on the day after the promise passes as on time.
SELECT d.driver_id,
       d.full_name,
       COUNT(*) AS deliveries
FROM drivers d
JOIN shipments s ON s.driver_id = d.driver_id
WHERE s.promised_date >= DATE '2025-06-01'
  AND s.promised_date <  DATE '2025-07-01'
GROUP BY d.driver_id, d.full_name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL
                           OR s.delivered_at > s.promised_date + INTERVAL '1 day') = 0
ORDER BY deliveries DESC, d.driver_id;
