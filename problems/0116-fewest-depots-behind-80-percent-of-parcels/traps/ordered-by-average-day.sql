-- Orders depots by their average open day, so a depot open for one busy day goes ahead of one that handled more over the week.
WITH weekly AS (
    SELECT date_trunc('week', volume_date)::date AS week_start,
           depot_id,
           SUM(parcels) AS parcels,
           AVG(parcels) AS per_day
    FROM depot_daily_volumes
    GROUP BY 1, 2
),
stacked AS (
    SELECT week_start,
           SUM(parcels) OVER (PARTITION BY week_start) AS total,
           SUM(parcels) OVER (PARTITION BY week_start ORDER BY per_day DESC, depot_id) AS running,
           ROW_NUMBER() OVER (PARTITION BY week_start ORDER BY per_day DESC, depot_id) AS place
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
