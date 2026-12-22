-- Takes 80% of the number of depots, largest first, instead of the depots behind 80% of the parcels.
WITH weekly AS (
    SELECT date_trunc('week', volume_date)::date AS week_start, depot_id, SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY 1, 2
),
placed AS (
    SELECT week_start, parcels,
           ROW_NUMBER() OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS place,
           COUNT(*) OVER (PARTITION BY week_start) AS depots
    FROM weekly
)
SELECT week_start, SUM(parcels) AS parcels, CEIL(0.8 * MAX(depots)) AS depots_needed,
       ROUND(100 * SUM(parcels) FILTER (WHERE place <= CEIL(0.8 * depots)) / SUM(parcels), 1) AS covered_pct
FROM placed
GROUP BY week_start
ORDER BY week_start;
