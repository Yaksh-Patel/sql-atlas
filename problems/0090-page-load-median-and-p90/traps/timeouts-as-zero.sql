-- Turns timeouts into 0 ms with COALESCE, so they count as the fastest loads and drag both percentiles down.
SELECT release,
       COUNT(load_ms) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY COALESCE(load_ms, 0)))::numeric, 1) AS median_ms,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY COALESCE(load_ms, 0)))::numeric, 1) AS p90_ms
FROM page_loads
GROUP BY release;
