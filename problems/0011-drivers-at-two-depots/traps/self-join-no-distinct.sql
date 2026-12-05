-- Self-join without DISTINCT: one row per pair of runs, so a driver repeats once per Harbourside run times Millbrook run.
SELECT h.driver_id
FROM runs h
JOIN runs m ON m.driver_id = h.driver_id
WHERE h.depot_id = 2 AND m.depot_id = 4;
