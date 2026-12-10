-- Uses PERCENTILE_DISC, which returns an actual load time instead of interpolating: the median of an even number of loads is the lower middle one.
SELECT release,
       COUNT(load_ms) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       ROUND((PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS median_ms,
       ROUND((PERCENTILE_DISC(0.9) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS p90_ms
FROM page_loads
GROUP BY release;
