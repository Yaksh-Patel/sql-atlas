-- Counts timed loads with COUNT(*), which counts the timeouts too.
SELECT release,
       COUNT(*) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS median_ms,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS p90_ms
FROM page_loads
GROUP BY release;
