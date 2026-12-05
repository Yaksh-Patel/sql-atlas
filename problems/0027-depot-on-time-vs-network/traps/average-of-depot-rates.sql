-- Takes the network rate as the plain average of the depot rates, so a depot with 2 deliveries weighs as much as one with 200.
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id,
           COUNT(*) AS delivered,
           100.0 * COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) / COUNT(*) AS pct
    FROM shipments
    WHERE promised_date >= DATE '2024-03-01' AND promised_date < DATE '2024-04-01'
      AND delivered_at IS NOT NULL
    GROUP BY origin_depot_id
),
network AS (SELECT AVG(pct) AS pct FROM per_depot)
SELECT d.depot_id, d.name AS depot_name, p.delivered,
       ROUND(p.pct, 1) AS on_time_pct,
       ROUND(n.pct, 1) AS network_on_time_pct,
       ROUND(p.pct - n.pct, 1) AS diff_pp
FROM per_depot p JOIN depots d ON d.depot_id = p.depot_id CROSS JOIN network n;
