-- Drops the depot filter: finds drivers who have worked at two or more depots, whichever they are.
SELECT driver_id
FROM runs
GROUP BY driver_id
HAVING COUNT(DISTINCT depot_id) >= 2;
