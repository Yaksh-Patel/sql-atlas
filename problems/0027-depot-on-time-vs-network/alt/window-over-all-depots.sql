-- Aggregate per depot once, then get the network totals with SUM(...) OVER () across the per-depot rows.
WITH per_depot AS (
    SELECT s.origin_depot_id AS depot_id,
           d.name AS depot_name,
           COUNT(*) AS delivered,
           SUM(CASE WHEN s.delivered_at::date <= s.promised_date THEN 1 ELSE 0 END) AS on_time
    FROM shipments s
    JOIN depots d ON d.depot_id = s.origin_depot_id
    WHERE s.promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31'
      AND s.delivered_at IS NOT NULL
    GROUP BY s.origin_depot_id, d.name
),
rates AS (
    SELECT depot_id, depot_name, delivered,
           100.0 * on_time / delivered AS depot_pct,
           100.0 * SUM(on_time) OVER () / SUM(delivered) OVER () AS network_pct
    FROM per_depot
)
SELECT depot_id, depot_name, delivered,
       ROUND(depot_pct, 1) AS on_time_pct,
       ROUND(network_pct, 1) AS network_on_time_pct,
       ROUND(depot_pct - network_pct, 1) AS diff_pp
FROM rates;
