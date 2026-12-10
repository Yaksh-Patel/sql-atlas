-- Counts timed loads and timeouts with SUM(CASE …), and casts load_ms to numeric before the percentile so the result is already numeric.
SELECT release,
       SUM(CASE WHEN load_ms IS NOT NULL THEN 1 ELSE 0 END) AS timed_loads,
       SUM(CASE WHEN load_ms IS NULL THEN 1 ELSE 0 END) AS timeouts,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms::numeric)::numeric, 1) AS median_ms,
       ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY load_ms::numeric)::numeric, 1) AS p90_ms
FROM page_loads
GROUP BY release;
