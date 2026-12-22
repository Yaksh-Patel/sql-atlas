-- Groups by calendar year as well as week, so the week that contains 1 January is split in two.
WITH weekly AS (
    SELECT EXTRACT(YEAR FROM volume_date) AS y,
           date_trunc('week', volume_date)::date AS week_start,
           depot_id,
           SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY 1, 2, 3
),
stacked AS (
    SELECT y, week_start,
           SUM(parcels) OVER (PARTITION BY y, week_start) AS total,
           SUM(parcels) OVER (PARTITION BY y, week_start ORDER BY parcels DESC, depot_id) AS running,
           ROW_NUMBER() OVER (PARTITION BY y, week_start ORDER BY parcels DESC, depot_id) AS place
    FROM weekly
)
SELECT week_start,
       total AS parcels,
       MIN(place) AS depots_needed,
       ROUND(100 * MIN(running) / total, 1) AS covered_pct
FROM stacked
WHERE running >= 0.8 * total
GROUP BY y, week_start, total
ORDER BY week_start;
