-- Starts from depots with a LEFT JOIN and filters in the ON clause, so depots with no March deliveries come back with a count of 0 and NULL rates.
WITH per_depot AS (
    SELECT d.depot_id, d.name AS depot_name,
           COUNT(s.shipment_id) AS delivered,
           COUNT(s.shipment_id) FILTER (WHERE s.delivered_at::date <= s.promised_date) AS on_time
    FROM depots d
    LEFT JOIN shipments s
      ON s.origin_depot_id = d.depot_id
     AND s.promised_date >= DATE '2024-03-01' AND s.promised_date < DATE '2024-04-01'
     AND s.delivered_at IS NOT NULL
    GROUP BY d.depot_id, d.name
),
network AS (SELECT 100.0 * SUM(on_time) / SUM(delivered) AS pct FROM per_depot)
SELECT p.depot_id, p.depot_name, p.delivered,
       ROUND(100.0 * p.on_time / NULLIF(p.delivered, 0), 1) AS on_time_pct,
       ROUND(n.pct, 1) AS network_on_time_pct,
       ROUND(100.0 * p.on_time / NULLIF(p.delivered, 0) - n.pct, 1) AS diff_pp
FROM per_depot p CROSS JOIN network n;
