-- Counts runs instead of depots: two runs from the same depot pass HAVING COUNT(*) >= 2.
SELECT driver_id
FROM runs
WHERE depot_id IN (2, 4)
GROUP BY driver_id
HAVING COUNT(*) >= 2;
