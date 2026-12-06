-- Builds the route as text, checks for loops with delimiters around each id, and turns the text back into numbers to break ties.
WITH RECURSIVE routes AS (
    SELECT to_depot_id AS depot_id, '1 > ' || to_depot_id AS route, 1 AS legs, hours::numeric AS total_hours
    FROM trunk_links
    WHERE from_depot_id = 1
    UNION ALL
    SELECT l.to_depot_id, r.route || ' > ' || l.to_depot_id, r.legs + 1, r.total_hours + l.hours
    FROM routes r
    JOIN trunk_links l ON l.from_depot_id = r.depot_id
    WHERE position(' ' || l.to_depot_id || ' ' IN ' ' || r.route || ' ') = 0
)
SELECT depot_id, legs, total_hours, route
FROM (
    SELECT DISTINCT ON (depot_id) depot_id, legs, total_hours, route
    FROM routes
    ORDER BY depot_id, total_hours, legs, string_to_array(route, ' > ')::int[]
) best
ORDER BY depot_id;
