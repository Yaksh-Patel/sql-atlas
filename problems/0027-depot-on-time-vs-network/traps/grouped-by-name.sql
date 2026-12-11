-- Groups by the depot name: two depots sharing a name are merged.
WITH p AS (SELECT d.name, MIN(d.depot_id) AS depot_id, COUNT(*) AS delivered, COUNT(*) FILTER (WHERE s.delivered_at::date <= s.promised_date) AS on_time
  FROM shipments s JOIN depots d ON d.depot_id = s.origin_depot_id
  WHERE s.promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31' AND s.delivered_at IS NOT NULL GROUP BY d.name)
SELECT depot_id, name AS depot_name, delivered, ROUND(100.0 * on_time / delivered, 1) AS on_time_pct,
       ROUND(100.0 * SUM(on_time) OVER () / SUM(delivered) OVER (), 1) AS network_on_time_pct,
       ROUND(100.0 * on_time / delivered - 100.0 * SUM(on_time) OVER () / SUM(delivered) OVER (), 1) AS diff_pp
FROM p;
