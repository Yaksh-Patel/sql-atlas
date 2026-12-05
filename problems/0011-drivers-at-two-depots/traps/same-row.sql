-- Asks one row to be from both depots at once; no run is, so the answer is always empty.
SELECT DISTINCT driver_id
FROM runs
WHERE depot_id = 2 AND depot_id = 4;
