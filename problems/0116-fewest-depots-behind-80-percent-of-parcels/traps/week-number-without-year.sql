-- Groups by week number alone, so the same week of two years is added together.
WITH weekly AS (
    SELECT MIN(date_trunc('week', MIN(volume_date))::date) OVER (PARTITION BY EXTRACT(WEEK FROM volume_date)) AS week_start,
           depot_id,
           SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY EXTRACT(WEEK FROM volume_date), depot_id
),
stacked AS (
    SELECT week_start,
           SUM(parcels) OVER (PARTITION BY week_start) AS total,
           SUM(parcels) OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS running,
           ROW_NUMBER() OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS place
    FROM weekly
)
SELECT week_start,
       total AS parcels,
       MIN(place) AS depots_needed,
       ROUND(100 * MIN(running) / total, 1) AS covered_pct
FROM stacked
WHERE running >= 0.8 * total
GROUP BY week_start, total
ORDER BY week_start;
