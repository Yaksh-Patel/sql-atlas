-- Average a 0/1 on-time flag per depot, and compute the network rate in a scalar subquery over the same shipments.
WITH march AS (
    SELECT origin_depot_id,
           CASE WHEN delivered_at::date <= promised_date THEN 1 ELSE 0 END AS on_time
    FROM shipments
    WHERE date_trunc('month', promised_date) = DATE '2024-03-01'
      AND delivered_at IS NOT NULL
)
SELECT d.depot_id,
       d.name AS depot_name,
       COUNT(*) AS delivered,
       ROUND(100 * AVG(m.on_time), 1) AS on_time_pct,
       ROUND((SELECT 100 * AVG(on_time) FROM march), 1) AS network_on_time_pct,
       ROUND(100 * AVG(m.on_time) - (SELECT 100 * AVG(on_time) FROM march), 1) AS diff_pp
FROM march m
JOIN depots d ON d.depot_id = m.origin_depot_id
GROUP BY d.depot_id, d.name;
