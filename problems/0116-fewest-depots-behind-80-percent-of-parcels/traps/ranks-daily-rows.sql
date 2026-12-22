-- Never totals the days per depot, so it counts depot-days, not depots.
WITH stacked AS (
    SELECT date_trunc('week', volume_date)::date AS week_start,
           SUM(parcels) OVER (PARTITION BY date_trunc('week', volume_date)) AS total,
           SUM(parcels) OVER (PARTITION BY date_trunc('week', volume_date)
                              ORDER BY parcels DESC, depot_id, volume_date) AS running,
           ROW_NUMBER() OVER (PARTITION BY date_trunc('week', volume_date)
                              ORDER BY parcels DESC, depot_id, volume_date) AS place
    FROM depot_daily_volumes
)
SELECT week_start, total AS parcels, MIN(place) AS depots_needed,
       ROUND(100.0 * MIN(running) / total, 1) AS covered_pct
FROM stacked
WHERE running >= 0.8 * total
GROUP BY week_start, total
ORDER BY week_start;
