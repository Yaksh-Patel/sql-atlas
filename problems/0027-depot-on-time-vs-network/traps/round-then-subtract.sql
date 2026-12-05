-- Subtracts the two rounded rates instead of rounding the exact difference, so the gap can be 0.1 off.
WITH per_depot AS (
    SELECT origin_depot_id AS depot_id,
           COUNT(*) AS delivered,
           COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
    FROM shipments
    WHERE promised_date >= DATE '2024-03-01' AND promised_date < DATE '2024-04-01'
      AND delivered_at IS NOT NULL
    GROUP BY origin_depot_id
),
rates AS (
    SELECT p.depot_id, p.delivered,
           ROUND(100.0 * p.on_time / p.delivered, 1) AS on_time_pct,
           ROUND(100.0 * SUM(p.on_time) OVER () / SUM(p.delivered) OVER (), 1) AS network_on_time_pct
    FROM per_depot p
)
SELECT r.depot_id, d.name AS depot_name, r.delivered, r.on_time_pct, r.network_on_time_pct,
       r.on_time_pct - r.network_on_time_pct AS diff_pp
FROM rates r JOIN depots d ON d.depot_id = r.depot_id;
