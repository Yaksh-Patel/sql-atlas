-- LEFT JOINs the on-time counts without COALESCE: a depot with nothing on time shows NULL rates instead of 0.0.
WITH march AS (SELECT * FROM shipments WHERE promised_date BETWEEN DATE '2024-03-01' AND DATE '2024-03-31' AND delivered_at IS NOT NULL),
del AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS delivered FROM march GROUP BY 1),
ont AS (SELECT origin_depot_id AS depot_id, COUNT(*) AS on_time FROM march WHERE delivered_at::date <= promised_date GROUP BY 1),
net AS (SELECT 100.0 * (SELECT COUNT(*) FROM march WHERE delivered_at::date <= promised_date) / NULLIF((SELECT COUNT(*) FROM march), 0) AS pct)
SELECT d.depot_id, d.name AS depot_name, del.delivered, ROUND(100.0 * ont.on_time / del.delivered, 1) AS on_time_pct,
       ROUND(net.pct, 1) AS network_on_time_pct, ROUND(100.0 * ont.on_time / del.delivered - net.pct, 1) AS diff_pp
FROM del LEFT JOIN ont USING (depot_id) JOIN depots d USING (depot_id) CROSS JOIN net;
