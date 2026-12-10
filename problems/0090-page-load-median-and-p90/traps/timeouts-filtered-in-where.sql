-- Drops timeouts in WHERE, so the timeouts column is always 0 and a release whose loads all timed out disappears.
SELECT release,
       COUNT(load_ms) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS median_ms,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS p90_ms
FROM page_loads
WHERE load_ms IS NOT NULL
GROUP BY release;
