-- Drivers with a Harbourside run for whom a Millbrook run also exists; DISTINCT collapses their many runs.
SELECT DISTINCT r.driver_id
FROM runs r
WHERE r.depot_id = 2
  AND EXISTS (SELECT 1 FROM runs m WHERE m.driver_id = r.driver_id AND m.depot_id = 4);
