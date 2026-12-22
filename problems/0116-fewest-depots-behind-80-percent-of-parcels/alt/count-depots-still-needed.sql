-- Count the depots whose larger neighbours haven't reached 80% before them: each of those is needed, including the one that crosses.
WITH weekly AS (
    SELECT date_trunc('week', volume_date)::date AS week_start, depot_id, SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY 1, 2
),
stacked AS (
    SELECT week_start, parcels,
           SUM(parcels) OVER (PARTITION BY week_start) AS total,
           COALESCE(SUM(parcels) OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id
                                       ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS ahead
    FROM weekly
)
SELECT week_start,
       total AS parcels,
       COUNT(*) AS depots_needed,
       ROUND(100 * SUM(parcels) / total, 1) AS covered_pct
FROM stacked
WHERE ahead < 0.8 * total
GROUP BY week_start, total
ORDER BY week_start;
