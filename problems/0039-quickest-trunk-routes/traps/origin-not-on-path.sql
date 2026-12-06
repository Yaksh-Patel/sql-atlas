-- Starts the visited path at the first stop, not at Northgate, so a loop back to Northgate is reported as a route to depot 1.
WITH RECURSIVE routes AS (
    SELECT to_depot_id AS depot_id, ARRAY[to_depot_id] AS path, 1 AS legs, hours::numeric AS total_hours
    FROM trunk_links
    WHERE from_depot_id = 1
    UNION ALL
    SELECT l.to_depot_id, r.path || l.to_depot_id, r.legs + 1, r.total_hours + l.hours
    FROM routes r
    JOIN trunk_links l ON l.from_depot_id = r.depot_id
    WHERE l.to_depot_id <> ALL (r.path)
)
SELECT DISTINCT ON (depot_id) depot_id, legs, total_hours, '1 > ' || array_to_string(path, ' > ') AS route
FROM routes
ORDER BY depot_id, total_hours, legs, path;
