-- Divides one bigint count by another, so the depot rate is truncated to a whole number before it is rounded.
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id,
           COUNT(*) AS delivered,
           COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
    FROM shipments
    WHERE promised_date >= DATE '2024-03-01' AND promised_date < DATE '2024-04-01'
      AND delivered_at IS NOT NULL
    GROUP BY origin_depot_id
),
network AS (SELECT 100 * SUM(on_time) / SUM(delivered) AS pct FROM per_depot)
SELECT d.depot_id, d.name AS depot_name, p.delivered,
       ROUND(100 * p.on_time / p.delivered, 1) AS on_time_pct,
       ROUND(n.pct, 1) AS network_on_time_pct,
       ROUND(100 * p.on_time / p.delivered - n.pct, 1) AS diff_pp
FROM per_depot p JOIN depots d ON d.depot_id = p.depot_id CROSS JOIN network n;
