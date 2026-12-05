-- Never drops shipments still in transit: they land in the denominator and count as not on time.
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id,
           COUNT(*) AS delivered,
           COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
    FROM shipments
    WHERE promised_date >= DATE '2024-03-01' AND promised_date < DATE '2024-04-01'
    GROUP BY origin_depot_id
),
network AS (SELECT 100.0 * SUM(on_time) / SUM(delivered) AS pct FROM per_depot)
SELECT d.depot_id, d.name AS depot_name, p.delivered,
       ROUND(100.0 * p.on_time / p.delivered, 1) AS on_time_pct,
       ROUND(n.pct, 1) AS network_on_time_pct,
       ROUND(100.0 * p.on_time / p.delivered - n.pct, 1) AS diff_pp
FROM per_depot p JOIN depots d ON d.depot_id = p.depot_id CROSS JOIN network n;
