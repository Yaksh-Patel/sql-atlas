-- Same recursive walk, but picks each depot's best route with ROW_NUMBER instead of DISTINCT ON.
WITH RECURSIVE routes AS (
    SELECT to_depot_id AS depot_id, ARRAY[1, to_depot_id] AS path, hours::numeric AS total_hours
    FROM trunk_links
    WHERE from_depot_id = 1
    UNION ALL
    SELECT l.to_depot_id, r.path || l.to_depot_id, r.total_hours + l.hours
    FROM routes r
    JOIN trunk_links l ON l.from_depot_id = r.depot_id
    WHERE NOT l.to_depot_id = ANY (r.path)
),
ranked AS (
    SELECT depot_id, path, total_hours,
           cardinality(path) - 1 AS legs,
           ROW_NUMBER() OVER (PARTITION BY depot_id
                              ORDER BY total_hours, cardinality(path), path) AS pick
    FROM routes
)
SELECT depot_id, legs, total_hours, array_to_string(path, ' > ') AS route
FROM ranked
WHERE pick = 1
ORDER BY depot_id;
