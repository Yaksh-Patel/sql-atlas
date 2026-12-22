-- Keeps depots while the running share is at or under 80%, so the depot that crosses the line is left out, and a week whose largest depot passes 80% disappears.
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
           SUM(parcels) OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS running,
           ROW_NUMBER() OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS place
    FROM weekly
)
SELECT week_start,
       total AS parcels,
       MAX(place) AS depots_needed,
       ROUND(100 * MAX(running) / total, 1) AS covered_pct
FROM stacked
WHERE running <= 0.8 * total
GROUP BY week_start, total
ORDER BY week_start;
