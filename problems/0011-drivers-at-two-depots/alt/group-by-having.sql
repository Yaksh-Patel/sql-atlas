-- Keeps only runs from the two depots, then asks for drivers who have both of them.
SELECT driver_id
FROM runs
WHERE depot_id IN (2, 4)
GROUP BY driver_id
HAVING COUNT(DISTINCT depot_id) = 2;
