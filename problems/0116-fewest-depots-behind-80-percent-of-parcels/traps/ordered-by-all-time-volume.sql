-- Orders every week's depots by their volume over the whole table, not by that week's volume.
WITH weekly AS (
    SELECT date_trunc('week', volume_date)::date AS week_start,
           depot_id,
           SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY 1, 2
),
stacked AS (
    SELECT week_start,
           SUM(parcels) OVER (PARTITION BY week_start) AS total,
           SUM(parcels) OVER (PARTITION BY week_start ORDER BY all_time DESC, depot_id) AS running,
           ROW_NUMBER() OVER (PARTITION BY week_start ORDER BY all_time DESC, depot_id) AS place
    FROM (SELECT *, SUM(parcels) OVER (PARTITION BY depot_id) AS all_time FROM weekly) AS w
)
SELECT week_start,
       total AS parcels,
       MIN(place) AS depots_needed,
       ROUND(100 * MIN(running) / total, 1) AS covered_pct
FROM stacked
WHERE running >= 0.8 * total
GROUP BY week_start, total
ORDER BY week_start;
