-- Asks PERCENTILE_CONT for an array of fractions in one pass, then picks out the two results; FILTER counts the timeouts.
SELECT release,
       timed_loads,
       timeouts,
       ROUND(pcts[1]::numeric, 1) AS median_ms,
       ROUND(pcts[2]::numeric, 1) AS p90_ms
FROM (
    SELECT release,
           COUNT(load_ms) AS timed_loads,
           COUNT(*) FILTER (WHERE load_ms IS NULL) AS timeouts,
           PERCENTILE_CONT(ARRAY[0.5, 0.9]) WITHIN GROUP (ORDER BY load_ms) AS pcts
    FROM page_loads
    GROUP BY release
) AS per_release;
