-- Reads "both" as "either": IN (2, 4) is a UNION of the two lists, not an intersection.
SELECT DISTINCT driver_id
FROM runs
WHERE depot_id IN (2, 4);
