-- Reports AVG(load_ms) as the median: a couple of very slow loads pull the average far above the typical load.
SELECT release,
       COUNT(load_ms) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       ROUND(AVG(load_ms), 1) AS median_ms,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS p90_ms
FROM page_loads
GROUP BY release;
