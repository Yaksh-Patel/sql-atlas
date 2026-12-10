-- Casts the percentiles to int to get a plain number, which rounds to whole milliseconds instead of 1 decimal place.
SELECT release,
       COUNT(load_ms) AS timed_loads,
       COUNT(*) - COUNT(load_ms) AS timeouts,
       (PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::int AS median_ms,
       (PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY load_ms))::int AS p90_ms
FROM page_loads
GROUP BY release;
