-- No window function: join each depot to itself and the depots ahead of it (more parcels, or equal and a lower id), then keep each week's first depot to reach 80%.
WITH weekly AS (
    SELECT date_trunc('week', volume_date)::date AS week_start, depot_id, SUM(parcels) AS parcels
    FROM depot_daily_volumes
    GROUP BY 1, 2
),
totals AS (
    SELECT week_start, SUM(parcels) AS total
    FROM weekly
    GROUP BY week_start
),
stacked AS (
    SELECT a.week_start, a.depot_id, COUNT(*) AS place, SUM(b.parcels) AS running
    FROM weekly AS a
    JOIN weekly AS b
      ON b.week_start = a.week_start
     AND (b.parcels > a.parcels OR (b.parcels = a.parcels AND b.depot_id <= a.depot_id))
    GROUP BY a.week_start, a.depot_id
)
SELECT DISTINCT ON (s.week_start)
       s.week_start,
       t.total AS parcels,
       s.place AS depots_needed,
       ROUND(100 * s.running / t.total, 1) AS covered_pct
FROM stacked AS s
JOIN totals AS t ON t.week_start = s.week_start
WHERE s.running >= 0.8 * t.total
ORDER BY s.week_start, s.place;
